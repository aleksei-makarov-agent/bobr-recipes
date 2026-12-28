"""Check the EROFS input stream without requiring host erofs-utils."""

import io
import json
import os
from pathlib import Path
import subprocess
import sys
import tarfile
import tempfile

OS = Path(__file__).resolve().parents[2] / "os"
EPOCH = 315532800


def check(work):
    tree = work / "_tree"
    tree.mkdir()
    manifest = work / "manifest"
    long = "a" * 120
    data = bytes(range(256)) * 2048 + b"end"
    entries = [
        {"schema": "bobr-fs-tree-manifest"},
        {"p": "", "t": "d", "m": 0o750, "u": 12, "g": 34},
        {"p": long, "t": "f", "h": "1" * 64},
        {"p": "copy", "t": "f", "h": "1" * 64},
        {"p": "exec", "t": "f", "h": "2" * 64},
        {"p": "link", "t": "l", "u": 56, "g": 78, "x": long},
        {"p": "zero", "t": "f", "h": "3" * 64},
        {"p": "zero2", "t": "f", "h": "3" * 64},
    ]
    manifest.write_text("".join(json.dumps(e) + "\n" for e in entries))
    (tree / long).write_bytes(data)
    (tree / long).chmod(0o640)
    (tree / "exec").write_bytes(data)
    (tree / "exec").chmod(0o750)
    (tree / "link").symlink_to(long)
    (tree / "zero").touch()
    pairs = [(long, "copy"), ("zero", "zero2")]
    for original, alias in pairs:
        os.link(tree / original, tree / alias)

    def stream():
        return subprocess.check_output(
            [sys.executable, OS / "fs-tree-to-tar.py", manifest, tree],
            env=dict(os.environ, SOURCE_DATE_EPOCH=str(EPOCH)),
        )

    linked = stream()
    for original, alias in pairs:
        (tree / alias).unlink()
        (tree / alias).write_bytes((tree / original).read_bytes())
        (tree / alias).chmod((tree / original).stat().st_mode & 0o7777)
    assert linked == stream()
    with tarfile.open(fileobj=io.BytesIO(linked)) as tar:
        assert tar.getnames() == [".", long, "copy", "exec", "link", "zero", "zero2"]
        assert all(m.mtime == EPOCH for m in tar)
        root = tar.getmember(".")
        assert (root.uid, root.gid, root.mode) == (12, 34, 0o750)
        sym = tar.getmember("link")
        assert sym.issym() and (sym.uid, sym.gid, sym.linkname) == (56, 78, long)
        for original, alias in pairs:
            assert tar.getmember(original).isfile()
            member = tar.getmember(alias)
            assert member.islnk() and member.linkname == original
        for path, mode in [(long, 0o640), ("exec", 0o750)]:
            member = tar.getmember(path)
            assert member.isfile() and member.mode == mode
            assert tar.extractfile(member).read() == data
        assert linked[tar.offset:] == bytes(1024)

    # A consumer that accepts truncated input must not mask a producer failure.
    (work / "tar_script").symlink_to(OS / "fs-tree-to-tar.py")
    mkfs = work / "mkfs.erofs"
    mkfs.write_text("#!/usr/bin/env bash\ncat >/dev/null\n")
    mkfs.chmod(0o755)
    env = dict(os.environ, PATH=f"{work}:{os.environ['PATH']}", BOBR_INPUTS_DIR=str(work),
               BOBR_OUT_DIR=str(work), SOURCE_DATE_EPOCH=str(EPOCH), BOBR_BUILD_SEED="f" * 64)
    cmd = ["bash", OS / "mk-erofs.sh"]
    subprocess.run(cmd, check=True, env=env)
    (tree / "exec").unlink()
    result = subprocess.run(cmd, env=env, stderr=subprocess.PIPE)
    assert result.returncode and b"FileNotFoundError" in result.stderr


with tempfile.TemporaryDirectory() as tmp:
    check(Path(tmp).resolve())
