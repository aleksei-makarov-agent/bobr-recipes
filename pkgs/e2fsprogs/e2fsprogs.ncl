let recipe = import "../../recipe-lib.ncl" in

fun pkgs =>
  let e2fsprogs_src = {
    nvchecker = {
      source = "git",
      git = "https://git.kernel.org/pub/scm/fs/ext2/e2fsprogs.git",
      include_regex = "v\\d+(?:\\.\\d+)+",
      prefix = "v",
    },
    version | default = "1.47.4",
    name = "e2fsprogs-src-%{version}",
    tag = "Source",
    object_hash | default = "2cec05f39c20ee621f14926195664e66e6017190ac8e4bbdb16d86082e43c5da",
    origin = {
      tag = "Http",
      url = "https://downloads.sourceforge.net/project/e2fsprogs/e2fsprogs/v%{version}/e2fsprogs-%{version}.tar.gz",
    },
  }
  in

  let buildscript_e2fsprogs = {
    name = "buildscript-e2fsprogs",
    tag = "Source",
    object_hash = import "e2fsprogs-build.sh.fsobj-hash" as 'Text,
    origin = {
      tag = "RecipePath",
      path = "pkgs/e2fsprogs/e2fsprogs-build.sh",
    },
  }
  in

  let e2fsprogs = {
    name = "e2fsprogs-%{inputs.source.version}",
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
        pkgs.diffutils,
        pkgs.pkgconf,
        pkgs.util_linux,
        pkgs.texinfo,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.util_linux_libs,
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
      script = buildscript_e2fsprogs,
      source = pkgs.e2fsprogs_src,
    },
  }
  in

  {
    include [
      e2fsprogs_src,
      e2fsprogs,
    ],
  }
