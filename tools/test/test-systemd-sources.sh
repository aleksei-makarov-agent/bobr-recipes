#!/usr/bin/env bash

# Check systemd's paired source/man-pages releases and derived splits.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
temporary="$(mktemp -d)"
trap 'rm -rf -- "${temporary}"' EXIT

cat > "${temporary}/pair.ncl" <<EOF_NICKEL
let recipe = import "${repo_root}/recipe-lib.ncl" in
let package_set = import "${repo_root}/bobrpkgs.ncl" in
let pair = fun second => package_set [fun _final => fun prev => {
  systemd_src = prev.systemd_src & { version = "261.2", object_hash = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa" },
  systemd_man_pages_src = prev.systemd_man_pages_src & { version = second, object_hash = "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb" },
}] in
let pkgs = pair "261.2" in
{
  graph = recipe.to_request { recipes_path = "${repo_root}" } pkgs pkgs.systemd,
  mismatch = (pair "261.3").systemd.name,
  setup_args = pkgs.systemd.config.setup_args,
  splits = [pkgs.systemd_libs.name, pkgs.systemd_dev.name],
}
EOF_NICKEL

nickel export --field graph "${temporary}/pair.ncl" | jq -e '
  .root.name == "systemd-261.2"
  and .[.root.inputs.source].object_hash == ("a" * 64)
  and .[.root.inputs.man_pages].object_hash == ("b" * 64)
' >/dev/null
nickel export --field setup_args "${temporary}/pair.ncl" |
  jq -e 'index("-Ddocdir=/usr/share/doc/systemd-261.2") != null' >/dev/null
nickel export --field splits "${temporary}/pair.ncl" |
  jq -e '. == ["systemd-libs-261.2", "systemd-dev-261.2"]' >/dev/null

if nickel export --field mismatch "${temporary}/pair.ncl" > /dev/null 2>"${temporary}/error"; then
  echo "systemd accepted mismatched releases" >&2
  exit 1
fi
rg -Fq "must match man pages version" "${temporary}/error"
