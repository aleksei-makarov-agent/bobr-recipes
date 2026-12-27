#!/usr/bin/env bash

# Validate the recipe language and shallow-check every raw recipe.

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
contract_file="${repo_root}/recipe-contract.ncl"
tmpdir="$(mktemp -d)"
trap 'rm -rf "${tmpdir}"' EXIT

run_case() {
  local name="$1"
  local expect="$2"
  local json_payload="$3"

  printf '%s\n' "${json_payload}" > "${tmpdir}/recipe.json"
  cat > "${tmpdir}/check.ncl" <<EOF_INNER
let contracts = import "${contract_file}" in
let recipe = import "./recipe.json" in
contracts.validate_recipe recipe
EOF_INNER

  if (cd "${tmpdir}" && nickel export check.ncl --format json >/dev/null 2>&1); then
    if [[ "${expect}" != "pass" ]]; then
      echo "expected failure for ${name}" >&2
      return 1
    fi
  else
    if [[ "${expect}" != "fail" ]]; then
      echo "expected success for ${name}" >&2
      return 1
    fi
  fi
}

rootfs_tree='{"name":"rootfs-tree","tag":"Tree","config":{"tree":{"entries":[{"type":"dir","path":"bin"}]}},"inputs":{}}'
source_node='{"name":"src","tag":"Source","object_hash":"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa","origin":{"tag":"Http","url":"https://example.invalid/src.tar.xz"}}'
patch_node='{"name":"patch","tag":"Source","object_hash":"dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd","origin":{"tag":"Http","url":"https://example.invalid/src.patch","unpack":false}}'
script_node='{"name":"script","tag":"Tree","config":{"tree":{"entries":[{"type":"file","path":"script.sh","text":"#!/bin/sh\n","executable":true}]}},"inputs":{}}'
crates_bundle='{"name":"crates","tag":"Bundle","config":{},"inputs":{"fixture_crate":'"${source_node}"'}}'

run_case "group" pass '{"name":"all","tag":"Group","config":{},"inputs":{"first":'"${script_node}"',"second":'"${rootfs_tree}"'}}'
run_case "source" pass '{"name":"script","tag":"Source","object_hash":"0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef","origin":{"tag":"RecipePath","path":"tests/script.sh"}}'
run_case "source-cutoff" pass '{"name":"script","tag":"Source","object_hash":"0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"}'
run_case "tree-file" pass '{"name":"hello-tree","tag":"Tree","config":{"tree":{"entries":[{"type":"file","path":"hello.txt","text":"hi\n","executable":false}]}},"inputs":{}}'
run_case "tree-dir" pass '{"name":"runtime-tree","tag":"Tree","config":{"tree":{"entries":[{"type":"dir","path":"dev"},{"type":"file","path":"etc/hostname","text":"bobr\n","executable":false}]}},"inputs":{}}'
run_case "tree-symlink" pass '{"name":"runtime-tree","tag":"Tree","config":{"tree":{"entries":[{"type":"dir","path":"usr/bin"},{"type":"symlink","path":"bin","target":"usr/bin"}]}},"inputs":{}}'
run_case "tree-merge" pass '{"name":"merged-tree","tag":"TreeMerge","config":{},"inputs":{"left":{"name":"left-tree","tag":"Tree","config":{"tree":{"entries":[{"type":"dir","path":"bin"}]}},"inputs":{}},"right":{"name":"right-tree","tag":"Tree","config":{"tree":{"entries":[{"type":"dir","path":"etc"}]}},"inputs":{}}}}'
run_case "tree-subset" pass '{"name":"runtime-subset","tag":"TreeSubset","config":{"include":["usr/lib/libfoo.so*"]},"inputs":{"tree":'"${rootfs_tree}"'}}'
run_case "tree-move" pass '{"name":"staged","tag":"TreeMove","config":{"strip_prefix":"stage"},"inputs":{"tree":'"${rootfs_tree}"'}}'
run_case "bad-tree-move-config" fail '{"name":"staged","tag":"TreeMove","config":{"strip_prefix":["stage"]},"inputs":{"tree":'"${rootfs_tree}"'}}'
run_case "missing-tree-move-input" fail '{"name":"staged","tag":"TreeMove","config":{"strip_prefix":"stage"},"inputs":{}}'
run_case "fs-tree-export" pass '{"name":"exported","tag":"FsTreeExport","config":{"copies":[{"from":"boot/bzImage","to":"bzImage"}]},"inputs":{"input":'"${rootfs_tree}"'}}'
run_case "rootfs-closure" pass '{"name":"pkg-rootfs","tag":"RootfsClosure","config":{},"inputs":{"root":'"${rootfs_tree}"'}}'
run_case "host-bundle" pass '{"name":"host-bundle","tag":"HostBundle","config":{"arch":"x86_64","policy":"strict","min_kernel":"4.19","library_dirs":["usr/lib"],"public_tools":{"demo":{"path":"usr/bin/demo","argv0":"demo","argument_prefix":[{"value":"-L"},{"source":"payload","path":"usr/share/demo"},{"source":"overrides","path":"data"}],"environment":{"TERMINFO_DIRS":{"operation":"replace","paths":[{"source":"payload","path":"usr/share/terminfo"}]}}}},"internal_tools":{"helper":{"path":"usr/libexec/helper"}},"environment":{"QEMU_AUDIO_DRV":{"operation":"default","values":["none"]},"XDG_DATA_DIRS":{"operation":"prepend","paths":[{"source":"payload","path":"usr/share"},{"source":"overrides","path":"share"}],"inherit":true,"host_default":["/usr/share"]}}},"inputs":{"_root":'"${rootfs_tree}"',"_launcher":'"${rootfs_tree}"',"overrides":'"${rootfs_tree}"'}}'
run_case "host-bundle-minimal" pass '{"name":"host-bundle","tag":"HostBundle","config":{"arch":"aarch64","library_dirs":[],"public_tools":{"demo":{"path":"usr/bin/demo"}}},"inputs":{"_root":'"${rootfs_tree}"',"_launcher":'"${rootfs_tree}"'}}'
run_case "host-bundle-missing-arch" fail '{"name":"host-bundle","tag":"HostBundle","config":{"library_dirs":[],"public_tools":{"demo":{"path":"usr/bin/demo"}}},"inputs":{"_root":'"${rootfs_tree}"',"_launcher":'"${rootfs_tree}"'}}'
run_case "host-bundle-invalid-arch" fail '{"name":"host-bundle","tag":"HostBundle","config":{"arch":"riscv64","library_dirs":[],"public_tools":{"demo":{"path":"usr/bin/demo"}}},"inputs":{"_root":'"${rootfs_tree}"',"_launcher":'"${rootfs_tree}"'}}'
run_case "host-bundle-missing-launcher" fail '{"name":"host-bundle","tag":"HostBundle","config":{"arch":"x86_64","library_dirs":["usr/lib"],"public_tools":{"demo":{"path":"usr/bin/demo"}}},"inputs":{"_root":'"${rootfs_tree}"'}}'
run_case "host-bundle-legacy-overrides" fail '{"name":"host-bundle","tag":"HostBundle","config":{"arch":"x86_64","library_dirs":["usr/lib"],"public_tools":{"demo":{"path":"usr/bin/demo"}}},"inputs":{"_root":'"${rootfs_tree}"',"_launcher":'"${rootfs_tree}"',"_overrides":'"${rootfs_tree}"'}}'
run_case "host-bundle-extra-input" fail '{"name":"host-bundle","tag":"HostBundle","config":{"arch":"x86_64","library_dirs":["usr/lib"],"public_tools":{"demo":{"path":"usr/bin/demo"}}},"inputs":{"_root":'"${rootfs_tree}"',"_launcher":'"${rootfs_tree}"',"extra":'"${rootfs_tree}"'}}'
run_case "host-bundle-empty-public-tools" fail '{"name":"host-bundle","tag":"HostBundle","config":{"arch":"x86_64","library_dirs":["usr/lib"],"public_tools":{}},"inputs":{"_root":'"${rootfs_tree}"',"_launcher":'"${rootfs_tree}"'}}'
run_case "host-bundle-unknown-config" fail '{"name":"host-bundle","tag":"HostBundle","config":{"arch":"x86_64","library_dirs":["usr/lib"],"public_tools":{"demo":{"path":"usr/bin/demo"}},"audit":{}},"inputs":{"_root":'"${rootfs_tree}"',"_launcher":'"${rootfs_tree}"'}}'
run_case "host-bundle-unknown-tool-field" fail '{"name":"host-bundle","tag":"HostBundle","config":{"arch":"x86_64","library_dirs":["usr/lib"],"public_tools":{"demo":{"path":"usr/bin/demo","visibility":"public"}}},"inputs":{"_root":'"${rootfs_tree}"',"_launcher":'"${rootfs_tree}"'}}'
run_case "host-bundle-invalid-argument" fail '{"name":"host-bundle","tag":"HostBundle","config":{"arch":"x86_64","library_dirs":["usr/lib"],"public_tools":{"demo":{"path":"usr/bin/demo","argument_prefix":[{"literal":"-L"}]}}},"inputs":{"_root":'"${rootfs_tree}"',"_launcher":'"${rootfs_tree}"'}}'
run_case "host-bundle-invalid-path-source" fail '{"name":"host-bundle","tag":"HostBundle","config":{"arch":"x86_64","library_dirs":["usr/lib"],"public_tools":{"demo":{"path":"usr/bin/demo"}},"environment":{"XDG_DATA_DIRS":{"operation":"replace","paths":[{"source":"host","path":"usr/share"}]}}},"inputs":{"_root":'"${rootfs_tree}"',"_launcher":'"${rootfs_tree}"'}}'
run_case "source-http" pass "${source_node}"
run_case "source-oci-registry" pass '{"name":"img","tag":"Source","object_hash":"bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb","origin":{"tag":"OciRegistry","image":"docker.io/library/alpine:latest","digest":"sha256:cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc","platform":{"os":"linux","architecture":"amd64"}}}'
# Bundle is the vendored-crates collector (cargo.ncl vendor_bundle); it was
# missing from the known-tag list until the tag table became the single
# source of truth.
run_case "bundle" pass '{"name":"crates","tag":"Bundle","config":{},"inputs":{"a-crate":'"${source_node}"'}}'
run_case "bundle-nonempty-config" fail '{"name":"crates","tag":"Bundle","config":{"x":1},"inputs":{"a-crate":'"${source_node}"'}}'
run_case "bundle-empty-inputs" fail '{"name":"crates","tag":"Bundle","config":{},"inputs":{}}'
run_case "autotools-stage-rootfs" pass '{"name":"pkg-rootfs","tag":"AutotoolsStageRootfs","config":{"configure_args":["--disable-nls"],"in_tree":true,"pre_configure":{"name":"patch","run_as":"build-user","argv":["patch","-p1","-i",""]},"post_install":[{"name":"fix-mode","run_as":"root","argv":["chmod","0755","/usr/bin/tool"]}]},"inputs":{"_rootfs":'"${rootfs_tree}"',"source":'"${source_node}"',"patch":'"${patch_node}"'}}'
run_case "autotools-package" pass '{"name":"pkg-package","tag":"Autotools","deps":{"build":['"${rootfs_tree}"'],"runtime":[]},"config":{"configure_args":["--disable-nls"]},"inputs":{"source":'"${source_node}"',"patch":'"${patch_node}"'}}'
run_case "legacy-autotools-in-tree" fail '{"name":"pkg-package","tag":"Autotools","deps":{"build":['"${rootfs_tree}"'],"runtime":[]},"config":{"in-tree":true},"inputs":{"source":'"${source_node}"'}}'
run_case "makefile-package" pass '{"name":"pkg-package","tag":"Makefile","deps":{"build":[],"runtime":[]},"config":{"make_args":["PREFIX=/usr"]},"inputs":{"source":'"${source_node}"',"patch":'"${patch_node}"'}}'
run_case "meson-rootfs" pass '{"name":"pkg-rootfs","tag":"MesonRootfs","config":{"setup_args":["--buildtype=release"],"pre_configure":{"name":"patch","run_as":"build-user","argv":["patch","-p1","-i",""]},"post_install":[{"name":"link","run_as":"root","argv":["ln","-svf","tool","/usr/bin/tool"]}]},"inputs":{"_rootfs":'"${rootfs_tree}"',"source":'"${source_node}"',"patch":'"${patch_node}"'}}'
run_case "meson-package" pass '{"name":"pkg-package","tag":"Meson","deps":{"build":[],"runtime":[]},"config":{"setup_args":["--buildtype=release"]},"inputs":{"source":'"${source_node}"',"patch":'"${patch_node}"'}}'
run_case "cmake-package" pass '{"name":"pkg-package","tag":"Cmake","deps":{"build":[],"runtime":[]},"config":{"cmake_args":["-DBUILD_TESTS=OFF"],"make_args":["-j1"]},"inputs":{"source":'"${source_node}"',"patch":'"${patch_node}"'}}'
run_case "cmake-package-empty-config" pass '{"name":"pkg-package","tag":"Cmake","deps":{"build":[],"runtime":[]},"config":{},"inputs":{"source":'"${source_node}"'}}'
run_case "missing-cmake-package-deps" fail '{"name":"pkg-package","tag":"Cmake","config":{"cmake_args":["-DBUILD_TESTS=OFF"]},"inputs":{"source":'"${source_node}"'}}'
run_case "bad-cmake-package-config" fail '{"name":"pkg-package","tag":"Cmake","deps":{"build":[],"runtime":[]},"config":{"cmake_args":"-DBUILD_TESTS=OFF"},"inputs":{"source":'"${source_node}"'}}'
run_case "perl-module-package" pass '{"name":"pkg-package","tag":"PerlModule","deps":{"build":[],"runtime":[]},"config":{"perl_args":["INSTALLDIRS=vendor"]},"inputs":{"source":'"${source_node}"'}}'
run_case "python-module-package" pass '{"name":"pkg-package","tag":"PythonModule","deps":{"build":[],"runtime":[]},"config":{"env":{"PYYAML_FORCE_LIBYAML":"0"},"source_subdir":"sub"},"inputs":{"source":'"${source_node}"'}}'
run_case "cargo-package" pass '{"name":"pkg-package","tag":"Cargo","deps":{"build":[],"runtime":[]},"config":{"bins":["pkg"]},"inputs":{"source":'"${source_node}"',"crates":'"${crates_bundle}"'}}'
run_case "cargo-package-missing-crates" fail '{"name":"pkg-package","tag":"Cargo","deps":{"build":[],"runtime":[]},"config":{},"inputs":{"source":'"${source_node}"'}}'
run_case "cargo-package-legacy-lock" fail '{"name":"pkg-package","tag":"Cargo","deps":{"build":[],"runtime":[]},"cargo_lock":{"version":3,"package":[]},"config":{},"inputs":{"source":'"${source_node}"'}}'
run_case "cargo-rootfs" pass '{"name":"pkg-rootfs","tag":"CargoRootfs","config":{},"inputs":{"_rootfs":'"${rootfs_tree}"',"source":'"${source_node}"',"crates":'"${crates_bundle}"'}}'
run_case "cargo-rootfs-missing-crates" fail '{"name":"pkg-rootfs","tag":"CargoRootfs","config":{},"inputs":{"_rootfs":'"${rootfs_tree}"',"source":'"${source_node}"'}}'
run_case "sandbox" pass '{"name":"sandbox","tag":"Sandbox","config":{"steps":[{"name":"install","run_as":"root","cwd":"/","argv":["/bin/sh","-c","true"]}]},"inputs":{"_rootfs":'"${rootfs_tree}"',"script":'"${script_node}"',"source":{"name":"src-tree","tag":"Tree","config":{"tree":{"entries":[{"type":"dir","path":"src"}]}},"inputs":{}}}}'
run_case "sandbox-stage-rootfs" pass '{"name":"sandbox-stage-rootfs","tag":"SandboxStageRootfs","config":{"steps":[{"name":"install","run_as":"root","cwd":"/stage","argv":["/bin/sh","-c","true"]}]},"inputs":{"_rootfs":'"${rootfs_tree}"',"script":'"${script_node}"',"source":{"name":"src-tree","tag":"Tree","config":{"tree":{"entries":[{"type":"dir","path":"src"}]}},"inputs":{}}}}'
run_case "sandbox-install-deps-package" pass '{"name":"sandbox-install-deps-package","tag":"SandboxInstallDeps","deps":{"build":[],"runtime":[]},"config":{"steps":[{"name":"install","run_as":"root","cwd":"/","argv":["/bin/sh","-c","true"]}]},"inputs":{"script":'"${script_node}"',"source":{"name":"src-tree","tag":"Tree","config":{"tree":{"entries":[{"type":"dir","path":"src"}]}},"inputs":{}}}}'
run_case "oci-extract" pass '{"name":"img-rootfs","tag":"OciExtract","config":{},"inputs":{"image":{"name":"img","tag":"Source","object_hash":"bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb","origin":{"tag":"OciRegistry","image":"docker.io/library/alpine:latest","digest":"sha256:cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc","platform":{"os":"linux","architecture":"amd64"}}}}}'

run_case "unknown-tag" fail '{"name":"bad","tag":"Demo","config":{},"inputs":{}}'
run_case "removed-text-tag" fail '{"name":"hello","tag":"Text","config":{"source":"hi","executable":false},"inputs":{}}'
run_case "unsupported-image-tag" fail '{"name":"img2","tag":"Image","config":{"mode":"bootstrap"},"inputs":{}}'
run_case "legacy-autotools-sandbox-tag" fail '{"name":"pkg","tag":"AutotoolsSandbox","config":{},"inputs":{}}'
run_case "legacy-autotools-container-tag" fail '{"name":"pkg","tag":"AutotoolsContainer","config":{},"inputs":{}}'
run_case "legacy-makefile-sandbox-tag" fail '{"name":"pkg","tag":"MakefileSandbox","config":{},"inputs":{}}'
run_case "legacy-meson-sandbox-tag" fail '{"name":"pkg","tag":"MesonSandbox","config":{},"inputs":{}}'
run_case "legacy-perl-module-sandbox-tag" fail '{"name":"pkg","tag":"PerlModuleSandbox","config":{},"inputs":{}}'
run_case "legacy-autotools-package-tag" fail '{"name":"pkg","tag":"AutotoolsPackage","config":{},"inputs":{}}'
run_case "legacy-makefile-package-tag" fail '{"name":"pkg","tag":"MakefilePackage","config":{},"inputs":{}}'
run_case "legacy-meson-package-tag" fail '{"name":"pkg","tag":"MesonPackage","config":{},"inputs":{}}'
run_case "legacy-perl-module-package-tag" fail '{"name":"pkg","tag":"PerlModulePackage","config":{},"inputs":{}}'
run_case "legacy-sandbox-package-tag" fail '{"name":"pkg","tag":"SandboxPackage","config":{},"inputs":{}}'
run_case "legacy-sandbox-rootfs-recipe-tag" fail '{"name":"pkg","tag":"SandboxRootfs","config":{},"inputs":{}}'
run_case "legacy-binary-tag" fail '{"name":"bin","tag":"Binary","config":{},"inputs":{}}'
run_case "legacy-container-tag" fail '{"name":"container","tag":"Container","config":{},"inputs":{}}'
run_case "legacy-ext4-rootfs-tag" fail '{"name":"rootfs","tag":"Ext4Rootfs","config":{"size_mib":256},"inputs":{}}'
run_case "legacy-rootfs-tag" fail '{"name":"rootfs-dir","tag":"Rootfs","config":{},"inputs":{}}'
run_case "tree-bad-install-shape" fail '{"name":"runtime-tree","tag":"Tree","config":{"tree":{"entries":[{"type":"dir","path":"dev"}]},"install":{"rules":[{"path":"**","attrs":{"uid":"0","gid":0}}]}},"inputs":{}}'
run_case "tree-bad-entry-type" fail '{"name":"runtime-tree","tag":"Tree","config":{"tree":{"entries":[{"type":"pipe","path":"lib"}]},"install":{"rules":[{"path":"**","attrs":{"uid":0,"gid":0,"directory_mode":493,"regular_file_mode":420,"executable_file_mode":493}}]}},"inputs":{}}'
run_case "tree-symlink-missing-target" fail '{"name":"runtime-tree","tag":"Tree","config":{"tree":{"entries":[{"type":"symlink","path":"lib"}]},"install":{"rules":[{"path":"**","attrs":{"uid":0,"gid":0,"directory_mode":493,"regular_file_mode":420,"executable_file_mode":493}}]}},"inputs":{}}'
run_case "missing-sandbox-rootfs" fail '{"name":"sandbox","tag":"Sandbox","config":{"steps":[{"name":"install","run_as":"root","cwd":"/","argv":["/bin/sh","-c","true"]}]},"inputs":{"script":'"${script_node}"'}}'
run_case "missing-autotools-package-source" fail '{"name":"pkg-package","tag":"Autotools","deps":{"build":[],"runtime":[]},"config":{},"inputs":{"patch":'"${patch_node}"'}}'
run_case "missing-makefile-package-source" fail '{"name":"pkg-package","tag":"Makefile","deps":{"build":[],"runtime":[]},"config":{},"inputs":{"patch":'"${patch_node}"'}}'
run_case "missing-meson-package-deps" fail '{"name":"pkg-package","tag":"Meson","config":{},"inputs":{"source":'"${source_node}"'}}'
run_case "sandbox-install-rejected" fail '{"name":"sandbox","tag":"Sandbox","config":{"steps":[{"name":"install","run_as":"root","cwd":"/","argv":["/bin/sh","-c","true"]}],"install":{"rules":[{"path":"**","attrs":{"uid":0,"gid":0,"directory_mode":493,"regular_file_mode":420,"executable_file_mode":493}}]}},"inputs":{"_rootfs":'"${rootfs_tree}"'}}'
run_case "autotools-stage-rootfs-install-rejected" fail '{"name":"pkg-rootfs","tag":"AutotoolsStageRootfs","config":{"configure_args":["--disable-nls"],"install":{"rules":[{"path":"**","attrs":{"uid":0,"gid":0,"directory_mode":493,"regular_file_mode":420,"executable_file_mode":493}}]}},"inputs":{"_rootfs":'"${rootfs_tree}"',"source":'"${source_node}"'}}'
run_case "meson-rootfs-build-dir-rejected" fail '{"name":"pkg-rootfs","tag":"MesonRootfs","config":{"build_dir":"build"},"inputs":{"_rootfs":'"${rootfs_tree}"',"source":'"${source_node}"'}}'
run_case "extra-top-level-field" pass '{"name":"hello","tag":"Tree","config":{"tree":{"entries":[{"type":"file","path":"hello.txt","text":"hi","executable":false}]}},"inputs":{},"extra":true}'
run_case "bad-group-config" fail '{"name":"all","tag":"Group","config":{"manifest":true},"inputs":{"first":'"${script_node}"'}}'
run_case "empty-group-inputs" fail '{"name":"all","tag":"Group","config":{},"inputs":{}}'
run_case "bad-source-http-archive-format" fail '{"name":"src","tag":"Source","object_hash":"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa","origin":{"tag":"Http","url":"https://example.invalid/src.tar.xz","archive_format":"tar-zst"}}'
run_case "bad-source-oci-registry-missing-platform" fail '{"name":"img","tag":"Source","object_hash":"bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb","origin":{"tag":"OciRegistry","image":"docker.io/library/alpine:latest","digest":"sha256:cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc"}}'
run_case "bad-tree-merge-config" fail '{"name":"merged-tree","tag":"TreeMerge","config":{"base":true},"inputs":{}}'
run_case "bad-tree-subset-config" fail '{"name":"runtime-subset","tag":"TreeSubset","config":{"include":"usr/lib/libfoo.so*"},"inputs":{"tree":'"${rootfs_tree}"'}}'
run_case "empty-tree-subset-config" fail '{"name":"runtime-subset","tag":"TreeSubset","config":{"include":[]},"inputs":{"tree":'"${rootfs_tree}"'}}'
run_case "empty-fs-tree-export-copies" fail '{"name":"exported","tag":"FsTreeExport","config":{"copies":[]},"inputs":{"input":'"${rootfs_tree}"'}}'
run_case "missing-tree-subset-input" fail '{"name":"runtime-subset","tag":"TreeSubset","config":{"include":["usr/lib/libfoo.so*"]},"inputs":{}}'
run_case "bad-rootfs-closure-config" fail '{"name":"pkg-rootfs","tag":"RootfsClosure","config":{"base":true},"inputs":{"root":'"${rootfs_tree}"'}}'

cat > "${tmpdir}/list-raw-pkgs.ncl" <<EOF_INNER
let raw_pkgs = (import "${repo_root}/bobrpkgs.ncl") [] in
std.record.fields raw_pkgs
EOF_INNER
attr_count="$(
  cd "${tmpdir}" &&
    nickel export list-raw-pkgs.ncl --format json | jq 'length'
)"

# Shallow-path cases: `shallow_recipe` is a contract (not a plain function),
# and its forcing is what makes it validate at all -- a lazily discarded
# result would silently pass everything. Keep negative cases here so a
# validation-is-a-no-op regression turns the suite red.
run_shallow_case() {
  local name="$1"
  local expect="$2"
  local json_payload="$3"

  printf '%s\n' "${json_payload}" > "${tmpdir}/shallow-recipe.json"
  cat > "${tmpdir}/check-shallow.ncl" <<EOF_INNER
let contracts = import "${contract_file}" in
let recipe = import "./shallow-recipe.json" in
let checked = recipe | contracts.shallow_recipe in
checked.tag
EOF_INNER

  if (cd "${tmpdir}" && nickel export check-shallow.ncl --format json >/dev/null 2>&1); then
    if [[ "${expect}" != "pass" ]]; then
      echo "expected shallow failure for ${name}" >&2
      return 1
    fi
  else
    if [[ "${expect}" != "fail" ]]; then
      echo "expected shallow success for ${name}" >&2
      return 1
    fi
  fi
}

run_shallow_case "shallow-tree" pass "${rootfs_tree}"
run_shallow_case "shallow-source" pass "${source_node}"
run_shallow_case "shallow-extra-local-fields" pass '{"name":"pkg","tag":"Group","config":{},"inputs":{"a":1},"version":"1.0"}'
run_shallow_case "shallow-unknown-tag" fail '{"name":"pkg","tag":"NoSuchBuilder","config":{},"inputs":{}}'
run_shallow_case "shallow-bad-config" fail '{"name":"staged","tag":"TreeMove","config":{"strip_prefix":["stage"]},"inputs":{"tree":1}}'
run_shallow_case "shallow-bad-name" fail '{"name":42,"tag":"Group","config":{},"inputs":{"a":1}}'
run_shallow_case "shallow-bad-source-origin" fail '{"name":"src","tag":"Source","object_hash":"aa","origin":{"tag":"Ftp","url":"x"}}'
run_shallow_case "shallow-bad-tree-entry" fail '{"name":"t","tag":"Tree","config":{"tree":{"entries":[{"type":"file","path":"x"}]}},"inputs":{}}'

cat > "${tmpdir}/check-shallow-raw-pkgs.ncl" <<EOF_INNER
let contracts = import "${contract_file}" in
let raw_pkgs = (import "${repo_root}/bobrpkgs.ncl") [] in
std.record.map
  (fun _ recipe => let checked = recipe | contracts.shallow_recipe in checked.tag)
  raw_pkgs
EOF_INNER

(cd "${tmpdir}" && nickel export check-shallow-raw-pkgs.ncl --format json >/dev/null)

echo "recipe contract smoke tests passed (${attr_count} raw recipes shallow-validated)"
