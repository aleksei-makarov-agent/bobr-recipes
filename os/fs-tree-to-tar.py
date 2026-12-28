"""Stream a validated Bobr fs-tree to mkfs.erofs, independent of host inodes."""

import json
import os
import stat
import sys
import tarfile


def write(data):
    while data:
        n = os.write(1, data)
        if not n:
            raise OSError("short write to tar pipe")
        data = data[n:]


def header(info):
    # GNU long names and link targets are understood by erofs-utils 1.8.6.
    write(info.tobuf(format=tarfile.GNU_FORMAT, encoding="utf-8"))


def pack(manifest, epoch):
    if json.loads(next(manifest)) != {"schema": "bobr-fs-tree-manifest"}:
        raise ValueError("unexpected fs-tree manifest schema")

    # Bobr validates paths and supplies parents before children in byte order.
    first = {}
    for line in manifest:
        entry = json.loads(line)
        path = entry["p"] or "."
        info = tarfile.TarInfo(path)
        info.mtime = epoch
        kind = entry["t"]
        if kind == "f":
            # The hash covers content AND mode/uid/gid. A materialized tree
            # can contain independent copies of the same fs-file.
            previous = first.get(entry["h"])
            if previous is not None:
                info.type = tarfile.LNKTYPE
                info.linkname = previous
                header(info)
                continue

            with open(path, "rb", buffering=0) as source:
                st = os.fstat(source.fileno())
                if not stat.S_ISREG(st.st_mode):
                    raise ValueError(f"not a regular file: {path}")
                info.mode = stat.S_IMODE(st.st_mode)
                info.uid, info.gid, info.size = st.st_uid, st.st_gid, st.st_size
                header(info)
                remaining = info.size
                while remaining:
                    sent = os.sendfile(1, source.fileno(), None, min(remaining, 1 << 30))
                    if not sent:
                        raise EOFError(f"short read: {path}")
                    remaining -= sent
                write(bytes(-info.size % tarfile.BLOCKSIZE))
            first[entry["h"]] = path
            continue

        info.uid, info.gid = entry["u"], entry["g"]
        if kind == "d":
            info.type, info.mode = tarfile.DIRTYPE, entry["m"]
        elif kind == "l":
            info.type, info.mode = tarfile.SYMTYPE, 0o777
            info.linkname = entry["x"]
        else:
            raise ValueError(f"unknown fs-tree entry type: {kind}")
        header(info)

    write(bytes(2 * tarfile.BLOCKSIZE))


if __name__ == "__main__":
    with open(sys.argv[1], encoding="utf-8") as manifest:
        os.chdir(sys.argv[2])
        pack(manifest, int(os.environ["SOURCE_DATE_EPOCH"]))
