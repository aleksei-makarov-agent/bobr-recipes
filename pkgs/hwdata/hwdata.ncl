let recipe = import "../../recipe-lib.ncl" in

fun pkgs =>
  let hwdata_src = {
    nvchecker = {
      source = "git",
      git = "https://github.com/vcrhonek/hwdata.git",
      include_regex = "v\\d+(?:\\.\\d+)+",
      prefix = "v",
    },
    version | default = "0.414",
    name = "hwdata-src-%{version}",
    tag = "Source",
    object_hash | default = "553944a95d4ffedab13745a16a9fa552394f05b273b4a8318b11b0d456b23159",
    origin = {
      tag = "Http",
      url = "https://github.com/vcrhonek/hwdata/archive/refs/tags/v%{version}.tar.gz",
    },
  }
  in

  let buildscript_hwdata = {
    name = "buildscript-hwdata",
    tag = "Source",
    object_hash = import "hwdata-build.sh.fsobj-hash" as 'Text,
    origin = {
      tag = "RecipePath",
      path = "pkgs/hwdata/hwdata-build.sh",
    },
  }
  in

  # Hardware identification data (pnp.ids/pci.ids/usb.ids) + hwdata.pc.
  # Build-time only: libdisplay-info reads pnp.ids to generate its EDID vendor
  # name table. Installed via a script rather than hwdata's Makefile, which is
  # incomplete in the git archive (missing generated hwdata.spec) and only
  # needed for distro packaging anyway.
  let hwdata = {
    name = "hwdata-%{inputs.source.version}",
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
      script = buildscript_hwdata,
      source = pkgs.hwdata_src,
    },
  }
  in

  {
    include [
      hwdata_src,
      hwdata,
    ],
  }
