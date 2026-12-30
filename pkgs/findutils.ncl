let recipe = import "../recipe-lib.ncl" in

fun pkgs =>
  let findutils_src = {
    nvchecker = {
      source = "git",
      git = "https://git.savannah.gnu.org/git/findutils.git",
      include_regex = "v\\d+(?:\\.\\d+)+",
      prefix = "v",
    },
    version | default = "4.11.0",
    name = "findutils-src-%{version}",
    tag = "Source",
    object_hash | default = "bfd19cb06cc71f3352d567e90284d8cdac02ac89774bbeadf0b533b0c11432fd",
    origin = {
      tag = "Http",
      url = [
        "https://ftp.gnu.org/gnu/findutils/findutils-%{version}.tar.xz",
        "https://mirrors.kernel.org/gnu/findutils/findutils-%{version}.tar.xz",
      ],
    },
  }
  in

  let findutils_gen1 = {
    name = "findutils-gen1-%{inputs.source.version}",
    tag = "AutotoolsStageRootfs",
    config = {
      configure_args = [
        "--disable-nls",
        "--without-selinux",
        "--localstatedir=/var/lib/locate",
      ],
    },
    inputs = {
      _rootfs = pkgs.oci_buildpack_deps_rootfs,
      source = pkgs.findutils_src,
    },
  }
  in

  let findutils = {
    name = "findutils-%{inputs.source.version}",
    tag = "AutotoolsStageRootfs",
    config = {
      configure_args = [
        "--disable-nls",
        "--without-selinux",
        "--localstatedir=/var/lib/locate",
      ],
    },
    inputs = {
      _rootfs = recipe.bootstrap_toolchain_rootfs pkgs "findutils-build-rootfs" [],
      source = pkgs.findutils_src,
    },
  }
  in

  {
    include [
      findutils_src,
      findutils_gen1,
      findutils,
    ],
  }
