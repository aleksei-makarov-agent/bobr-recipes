#!/usr/bin/env bash

# Check public Cargo source/vendor pairs and explicit crates inputs.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
temporary="$(mktemp -d)"
trap 'rm -rf -- "${temporary}"' EXIT

cat > "${temporary}/cargo.ncl" <<EOF_NICKEL
let recipe = import "${repo_root}/recipe-lib.ncl" in
let package_set = import "${repo_root}/bobrpkgs.ncl" in
let paired = fun crates_version => fun _final => fun prev => {
  bindgen_src = prev.bindgen_src & { version = "9.8.7", object_hash = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa" },
  bindgen_crates = prev.bindgen_crates & { version = crates_version },
} in
let lower = fun pkgs => fun target =>
  recipe.to_request { recipes_path = "${repo_root}" } pkgs target
in
let shared = package_set [paired "9.8.7"] in
let local = package_set [paired "9.8.7", fun _final => fun prev => {
  bindgen = prev.bindgen & {
    inputs.crates | force = prev.bindgen_crates & { name | force = "explicit-crates" },
  },
}] in
{
  paired_graph = lower shared shared.bindgen,
  explicit_graph = lower local local.bindgen,
  glycin_steps = (lower shared shared.glycin).root.config.steps,
  mismatch = (package_set [paired "9.8.6"]).bindgen.name,
}
EOF_NICKEL

nickel export >"${temporary}/result.json" <<EOF_NICKEL
std.record.remove "mismatch" (import "${temporary}/cargo.ncl")
EOF_NICKEL

jq -e '
  def pair($name):
    .root.name == "bindgen-9.8.7"
    and .[.root.inputs.source].object_hash == ("a" * 64)
    and (.[.root.inputs.crates] |
      .name == $name and .tag == "Bundle" and (.inputs | length > 0));
  (.paired_graph | pair("bindgen-9.8.7-crates"))
  and (.explicit_graph | pair("explicit-crates"))
  and ([.paired_graph.root.config.steps[].name] | index("bobr_verify_cargo_lock") == null)
' "${temporary}/result.json" >/dev/null

# Run the preflight with a recording stub, not a real Cargo installation.
jq -ej '
  .glycin_steps | map(.name) as $names
  | select(($names | index("bobr_build")) != null)
  | select(($names | index("bobr_verify_cargo_lock")) < ($names | index("bobr_build")))
  | map(select(.name == "bobr_verify_cargo_lock"))
  | select(length == 1 and .[0].cwd == "@{build}/source")
  | .[0].argv[] + "\u0000"
' "${temporary}/result.json" >"${temporary}/argv"
mapfile -d '' -t command <"${temporary}/argv"
cat >"${temporary}/cargo" <<'EOF'
#!/bin/sh
printf '%s\n' "$@" >>args
EOF
chmod +x "${temporary}/cargo"
(
  cd "${temporary}"
  PATH="$PWD" "${command[@]}"
  [[ "$(head -n1 args)" == metadata ]]
  grep -Fxq -- --locked args
  grep -Fxq -- --offline args
)

if nickel export --field mismatch "${temporary}/cargo.ncl" >/dev/null 2>"${temporary}/error"; then
  echo "bindgen accepted mismatched source/crates versions" >&2
  exit 1
fi
rg -Fq "must match vendored crates version" "${temporary}/error"
