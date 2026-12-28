#!/usr/bin/env bash

# Check SQLite's release-year URL and packed upstream version.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

nickel export <<EOF_NICKEL | jq -e '
  . == ["https://www.sqlite.org/2031/sqlite-autoconf-4071200.tar.gz",
        "https://www.sqlite.org/2032/sqlite-autoconf-5123400.tar.gz"]
' >/dev/null
let url = fun v => fun year =>
  let pkgs = (import "${repo_root}/bobrpkgs.ncl") [fun _final => fun prev => {
    sqlite_src = prev.sqlite_src & { version = v, release_year = year },
  }] in
  pkgs.sqlite.inputs.source.origin.url
in
[url "4.7.12" "2031", url "5.12.34" "2032"]
EOF_NICKEL
