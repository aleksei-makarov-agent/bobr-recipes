let recipe = import "../recipe-lib.ncl" in

fun pkgs =>
  let sed_src = {
    nvchecker = {
      source = "git",
      git = "https://git.savannah.gnu.org/git/sed.git",
      include_regex = "v\\d+(?:\\.\\d+)+",
      prefix = "v",
    },
    version | default = "4.10",
    name = "sed-src-%{version}",
    tag = "Source",
    object_hash | default = "b8e72182b2ec96a3574e2998c47b7aaa64cc20ce000d8e9ac313cc07cecf28c7",
    origin = {
      tag = "Http",
      url = [
        "https://ftp.gnu.org/gnu/sed/sed-%{version}.tar.xz",
        "https://mirrors.kernel.org/gnu/sed/sed-%{version}.tar.xz",
      ],
    },
  }
  in

  let sed_gen1 = {
    name = "sed-gen1-%{inputs.source.version}",
    tag = "AutotoolsStageRootfs",
    config = {
      configure_args = ["--disable-nls", "--without-selinux"],
    },
    inputs = {
      _rootfs = pkgs.oci_buildpack_deps_rootfs,
      source = pkgs.sed_src,
    },
  }
  in

  let sed = {
    name = "sed-%{inputs.source.version}",
    tag = "AutotoolsStageRootfs",
    config = {
      configure_args = ["--disable-nls", "--without-selinux"],
    },
    inputs = {
      _rootfs = recipe.bootstrap_toolchain_rootfs pkgs "sed-build-rootfs" [],
      source = pkgs.sed_src,
    },
  }
  in

  {
    include [
      sed_src,
      sed_gen1,
      sed,
    ],
  }
