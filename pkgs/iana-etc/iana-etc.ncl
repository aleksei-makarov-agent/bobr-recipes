let recipe = import "../../recipe-lib.ncl" in

fun pkgs =>
  let iana_etc_src = {
    version | default = "20261218",
    name = "iana-etc-src-%{version}",
    tag = "Source",
    object_hash | default = "2d35a6d23944366274dab9658cd9486c5e4cd1efe1fe812e5bebbea7eeabdfa5",
    origin = {
      tag = "Http",
      url = "https://github.com/Mic92/iana-etc/releases/download/%{version}/iana-etc-%{version}.tar.gz",
    },
  }
  in

  let buildscript_iana_etc = {
    name = "buildscript-iana-etc",
    tag = "Source",
    object_hash = import "iana-etc-build.sh.fsobj-hash" as 'Text,
    origin = {
      tag = "RecipePath",
      path = "pkgs/iana-etc/iana-etc-build.sh",
    },
  }
  in

  let iana_etc = {
    name = "iana-etc-%{inputs.source.version}",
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
      script = buildscript_iana_etc,
      source = pkgs.iana_etc_src,
    },
  }
  in

  {
    include [
      iana_etc_src,
      iana_etc,
    ],
  }
