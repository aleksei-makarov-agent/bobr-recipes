let recipe = import "../../recipe-lib.ncl" in

fun pkgs =>
  let man_pages_src = {
    nvchecker = {
      source = "git",
      git = "https://git.kernel.org/pub/scm/docs/man-pages/man-pages.git",
      include_regex = "man-pages-\\d+(?:\\.\\d+)+",
      prefix = "man-pages-",
    },
    version | default = "6.21",
    name = "man-pages-src-%{version}",
    tag = "Source",
    object_hash | default = "074b40760c7cf9ad5c8c26e92616435d433870a5d78cbaf6269aeea11b833aa6",
    origin = {
      tag = "Http",
      url = "https://www.kernel.org/pub/linux/docs/man-pages/man-pages-%{version}.tar.xz",
    },
  }
  in

  let buildscript_man_pages = {
    name = "buildscript-man-pages",
    tag = "Source",
    object_hash = import "man-pages-build.sh.fsobj-hash" as 'Text,
    origin = {
      tag = "RecipePath",
      path = "pkgs/man-pages/man-pages-build.sh",
    },
  }
  in

  let man_pages = {
    name = "man-pages-%{inputs.source.version}",
    tag = "SandboxInstallDeps",
    deps = {
      build = [
        pkgs.coreutils,
        pkgs.findutils,
        pkgs.make,
        pkgs.grep,
        pkgs.sed,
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
      script = buildscript_man_pages,
      source = pkgs.man_pages_src,
    },
  }
  in

  {
    include [
      man_pages_src,
      man_pages,
    ],
  }
