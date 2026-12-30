let recipe = import "../../recipe-lib.ncl" in

fun pkgs =>
  let wireless_regdb_src = {
    nvchecker = {
      source = "git",
      git = "https://git.kernel.org/pub/scm/linux/kernel/git/wens/wireless-regdb.git",
      include_regex = "master-\\d{4}-\\d{2}-\\d{2}",
      prefix = "master-",
      from_pattern = "-",
      to_pattern = ".",
    },
    version | default = "2026.09.03",
    name = "wireless-regdb-src-%{version}",
    tag = "Source",
    object_hash | default = "b22e0901227b820cd1c280abe681a15b773a5103a5e10dc442e94ebb34cbf58d",
    origin = {
      tag = "Http",
      url = [
        "https://mirrors.edge.kernel.org/pub/software/network/wireless-regdb/wireless-regdb-%{version}.tar.xz",
        "https://mirrors.kernel.org/pub/software/network/wireless-regdb/wireless-regdb-%{version}.tar.xz",
      ],
    },
  }
  in

  let buildscript_wireless_regdb = {
    name = "buildscript-wireless-regdb",
    tag = "Source",
    object_hash = import "wireless-regdb-build.sh.fsobj-hash" as 'Text,
    origin = {
      tag = "RecipePath",
      path = "pkgs/wireless-regdb/wireless-regdb-build.sh",
    },
  }
  in

  # The wireless regulatory database: which frequencies, bandwidths and transmit
  # powers are permitted in each country. cfg80211 loads it from
  # /lib/firmware/regulatory.db at init; without it the stack falls back to the
  # built-in world domain, the most restrictive one there is, so a real machine
  # would come up with its Wi-Fi needlessly crippled. Pure data -- versions are
  # release dates, and a new one means the rules changed somewhere.
  let wireless_regdb = {
    name = "wireless-regdb-%{inputs.source.version}",
    tag = "SandboxInstallDeps",
    deps = {
      build = [
        pkgs.coreutils,
        pkgs.findutils,
      ],
      runtime = [],
    },
    config = {
      steps = [
        recipe.prepare_source_step,
        {
          name = "install",
          run_as = "root",
          cwd = "@{build}",
          argv = ["@{script}"],
          env = {
            BOBR_SOURCE_DIR = "@{build}/source",
            BOBR_INSTALL_DIR = "/",
          },
        },
      ],
      script_config = {},
    },
    inputs = {
      script = buildscript_wireless_regdb,
      source = pkgs.wireless_regdb_src,
    },
  }
  in

  {
    include [
      wireless_regdb_src,
      wireless_regdb,
    ],
  }
