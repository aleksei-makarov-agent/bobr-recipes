let recipe = import "../recipe-lib.ncl" in

# tzdata -- the IANA time-zone database compiled into /usr/share/zoneinfo. glibc
# ships no zone data, so without this apps that resolve a *named* zone (the
# evolution-data-server calendar, ICU) get a NULL zone. Built from the IANA
# `tzcode` (for the `zic` compiler) plus the matching `tzdata` (the zone source
# files); a single zic run compiles the standard region files so that the
# aliases in `backward` resolve. Only the zoneinfo tree is kept.
# The code and data archives are public Sources and must use the same IANA
# release version.
fun pkgs =>
  let tzcode_src = {
    version | default = pkgs.tzdata_src.version,
    name = "tzcode-src-%{version}",
    tag = "Source",
    object_hash
      | default
      = "5a18da01393679ef2559214dc687563f7f3d05691f6f58b7fbc0166f3e796cd6",
    origin = {
      tag = "Http",
      url = "https://data.iana.org/time-zones/releases/tzcode%{version}.tar.gz",
    },
  }
  in

  let tzdata_src = {
    # AGENTS: Refresh the matching tzcode_src hash too.
    nvchecker = {
      source = "regex",
      url = "https://data.iana.org/time-zones/tzdb/version",
      regex = "^(\\d{4}[a-z])\\s*$",
    },
    version | default = "2026f",
    name = "tzdata-src-%{version}",
    tag = "Source",
    object_hash
      | default
      = "01b4a91cec5167ed48c11e8ab78f2048cead78ce94b0cafcad0ae8c5a3044d3d",
    origin = {
      tag = "Http",
      url = "https://data.iana.org/time-zones/releases/tzdata%{version}.tar.gz",
    },
  }
  in

  let matching_version = fun code_version =>
    fun data_version =>
      if code_version == data_version then
        code_version
      else
        std.fail_with "tzdata: tzcode version '%{code_version}' must match tzdata version '%{data_version}'"
  in

  let tzdata = {
    name = "tzdata-%{matching_version inputs.source.version inputs.tzdata.version}",
    tag = "SandboxInstallDeps",
    deps = {
      build = [
        pkgs.linux_headers,
        pkgs.glibc,
        pkgs.binutils,
        pkgs.gcc,
        pkgs.make,
        pkgs.coreutils,
        pkgs.gawk,
        pkgs.sed,
        pkgs.grep,
        pkgs.findutils,
      ],
      runtime = [],
    },
    config = {
      steps = [
        recipe.prepare_source_step,
        {
          name = "build_zoneinfo",
          run_as = "root",
          cwd = "@{build}/source",
          argv = [
            "/bin/bash",
            "-ec",
            m%"
              # tzcode is unpacked in the source dir; add the zone data files.
              tar -xf "$TZDATA_TARBALL"

              # Build just the zic compiler (no gettext in this toolchain).
              make CC=gcc CFLAGS="-O2 -DHAVE_GETTEXT=0" zic

              install -d "$OUT/usr/share/zoneinfo"
              # One zic invocation so Links in `backward` resolve against zones
              # defined by the region files in the same run. `-b fat` keeps the
              # 32/64-bit compatible format.
              ./zic -b fat -d "$OUT/usr/share/zoneinfo" \
                etcetera southamerica northamerica europe africa \
                antarctica asia australasia backward factory

              # The zone tables are needed by consumers that enumerate zones
              # rather than open a TZif by path -- notably libical (built against
              # system tzdata), which parses zone.tab to populate its builtin
              # zone list; without it every zone lookup returns NULL.
              install -m644 zone.tab zone1970.tab iso3166.tab leapseconds \
                "$OUT/usr/share/zoneinfo/"
            "%,
          ],
          env = {
            OUT = "/",
            TZDATA_TARBALL = "@{tzdata}",
          },
        },
      ],
      script_config = {},
    },
    inputs = {
      source = pkgs.tzcode_src,
      tzdata = pkgs.tzdata_src,
    },
  }
  in

  {
    include [
      tzcode_src,
      tzdata_src,
      tzdata,
    ],
  }
