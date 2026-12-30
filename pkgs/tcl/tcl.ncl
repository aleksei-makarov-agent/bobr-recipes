let recipe = import "../../recipe-lib.ncl" in

fun pkgs =>
  let tcl_src = {
    nvchecker = {
      source = "git",
      git = "https://github.com/tcltk/tcl.git",
      include_regex = "core-\\d+-\\d+-\\d+",
      prefix = "core-",
      from_pattern = "-",
      to_pattern = ".",
    },
    version | default = "9.1.0",
    name = "tcl-src-%{version}",
    tag = "Source",
    object_hash | default = "536c45543f64d6eb11832d97ba3494aacff046fbc5040273bd55258d0e448ff1",
    origin = {
      tag = "Http",
      url = [
        "https://downloads.sourceforge.net/project/tcl/Tcl/%{version}/tcl%{version}-src.tar.gz",
        "https://sourceforge.net/projects/tcl/files/Tcl/%{version}/tcl%{version}-src.tar.gz/download",
      ],
    },
  }
  in

  let buildscript_tcl = {
    name = "buildscript-tcl",
    tag = "Source",
    object_hash = import "tcl-build.sh.fsobj-hash" as 'Text,
    origin = {
      tag = "RecipePath",
      path = "pkgs/tcl/tcl-build.sh",
    },
  }
  in

  let tcl = {
    name = "tcl-%{inputs.source.version}",
    tag = "SandboxInstallDeps",
    deps = {
      build = [
        pkgs.linux_headers,
        pkgs.glibc,
        pkgs.zlib,
        pkgs.binutils,
        pkgs.gcc,
        pkgs.make,
        pkgs.coreutils,
        pkgs.gawk,
        pkgs.sed,
        pkgs.grep,
        pkgs.findutils,
        pkgs.diffutils,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.zlib,
      ],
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
      script = buildscript_tcl,
      source = pkgs.tcl_src,
    },
  }
  in

  {
    include [
      tcl_src,
      tcl,
    ],
  }
