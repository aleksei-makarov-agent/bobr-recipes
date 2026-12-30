#!/usr/bin/env bash

# The manual and both splits follow the same overlaid systemd release.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

nickel export <<EOF_NICKEL | jq -e '
  .graph as $g | $g.goals as $ids | $g.nodes as $nodes |
  $nodes[$ids[0]] as $systemd |
  [$ids[] | $nodes[.].name] == ["systemd-261.2", "systemd-libs-261.2", "systemd-dev-261.2"]
  and all($ids[1:][]; $nodes[.].inputs.tree == $ids[0])
  and $nodes[$systemd.inputs.source].object_hash == ("a" * 64)
  and ($systemd.inputs | has("man_pages") | not)
  and (.setup_args | index("-Dman=enabled") != null)
  and (.setup_args | index("-Ddocdir=/usr/share/doc/systemd-261.2") != null)
' >/dev/null
let recipe = import "${repo_root}/recipe-lib.ncl" in
let package_set = import "${repo_root}/bobrpkgs.ncl" in
let pkgs = package_set [fun _final => fun prev => {
  systemd_src = prev.systemd_src & { version = "261.2", object_hash = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa" },
}] in
{
  graph = recipe.to_request_goals { recipes_path = "${repo_root}" } pkgs [pkgs.systemd, pkgs.systemd_libs, pkgs.systemd_dev],
  setup_args = pkgs.systemd.config.setup_args,
}
EOF_NICKEL
