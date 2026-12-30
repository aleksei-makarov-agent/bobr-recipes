let recipe = import "../../recipe-lib.ncl" in

fun pkgs =>
  let iana_etc_src = {
    nvchecker = {
      source = "git",
      git = "https://github.com/Mic92/iana-etc.git",
      include_regex = "\\d+(?:\\.\\d+)*",
    },
    version | default = "20261224",
    name = "iana-etc-src-%{version}",
    tag = "Source",
    object_hash | default = "13d982c67a4f8c2bbea2d33fbddfcdabf006a54c98b0f2cc24256f71cb379d40",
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
