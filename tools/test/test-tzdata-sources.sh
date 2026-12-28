#!/usr/bin/env bash

# Check the paired IANA code and data Sources used to build zoneinfo.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
temporary="$(mktemp -d)"
trap 'rm -rf -- "${temporary}"' EXIT

cat > "${temporary}/pair.ncl" <<EOF_NICKEL
let recipe = import "${repo_root}/recipe-lib.ncl" in
let package_set = import "${repo_root}/bobrpkgs.ncl" in
let pair = fun second => package_set [fun _final => fun prev => {
  tzcode_src = prev.tzcode_src & { version = "2027a", object_hash = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa" },
  tzdata_src = prev.tzdata_src & { version = second, object_hash = "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb" },
}] in
let pkgs = pair "2027a" in
{
  graph = recipe.to_request { recipes_path = "${repo_root}" } pkgs pkgs.tzdata,
  mismatch = (pair "2027b").tzdata.name,
}
EOF_NICKEL

nickel export --field graph "${temporary}/pair.ncl" | jq -e '
  .root.name == "tzdata-2027a"
  and .[.root.inputs.source].object_hash == ("a" * 64)
  and .[.root.inputs.tzdata].object_hash == ("b" * 64)
' >/dev/null

if nickel export --field mismatch "${temporary}/pair.ncl" > /dev/null 2>"${temporary}/error"; then
  echo "tzdata accepted mismatched releases" >&2
  exit 1
fi
rg -Fq "must match tzdata version" "${temporary}/error"
