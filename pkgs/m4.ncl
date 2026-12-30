let recipe = import "../recipe-lib.ncl" in

fun pkgs =>
  let m4_src = {
    nvchecker = {
      source = "git",
      git = "https://git.savannah.gnu.org/git/m4.git",
      include_regex = "v\\d+(?:\\.\\d+)+",
      prefix = "v",
    },
    version | default = "1.4.21",
    name = "m4-src-%{version}",
    tag = "Source",
    object_hash | default = "f25c6ab51548a73a75558742fb031e0625d6485fe5f9155949d6486a2408ab66",
    origin = {
      tag = "Http",
      url = [
        "https://ftp.gnu.org/gnu/m4/m4-%{version}.tar.xz",
        "https://mirrors.kernel.org/gnu/m4/m4-%{version}.tar.xz",
      ],
    },
  }
  in

  let m4_gen1 = {
    name = "m4-gen1-%{inputs.source.version}",
    tag = "AutotoolsStageRootfs",
    config = {},
    inputs = {
      _rootfs = pkgs.oci_buildpack_deps_rootfs,
      source = pkgs.m4_src,
    },
  }
  in

  let m4 = {
    name = "m4-%{inputs.source.version}",
    tag = "AutotoolsStageRootfs",
    deps = {
      build = [],
      runtime = [
        pkgs.c_runtime,
      ],
    },
    config = {},
    inputs = {
      _rootfs = recipe.bootstrap_toolchain_rootfs pkgs "m4-build-rootfs" [],
      source = pkgs.m4_src,
    },
  }
  in

  {
    include [
      m4_src,
      m4_gen1,
      m4,
    ],
  }
