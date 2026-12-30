let recipe = import "../recipe-lib.ncl" in

fun pkgs =>
  # Both stages share this Source unless an overlay replaces inputs.source
  # on one consumer. Version is recipe metadata, not a Source wire field.
  let gzip_src = {
    nvchecker = {
      source = "git",
      git = "https://git.savannah.gnu.org/git/gzip.git",
      include_regex = "v\\d+(?:\\.\\d+)+",
      prefix = "v",
    },
    version | default = "1.15",
    name = "gzip-src-%{version}",
    tag = "Source",
    object_hash | default = "9aa0cc780dec156b8282844833b342ab7cb08c25d2cd9a1869cdd0df31deff48",
    origin = {
      tag = "Http",
      url = [
        "https://ftp.gnu.org/gnu/gzip/gzip-%{version}.tar.xz",
        "https://mirrors.kernel.org/gnu/gzip/gzip-%{version}.tar.xz",
      ],
    },
  }
  in

  let gzip_gen1 = {
    name = "gzip-gen1-%{inputs.source.version}",
    tag = "AutotoolsStageRootfs",
    config = {
      configure_args = ["--disable-nls"],
    },
    inputs = {
      _rootfs = pkgs.oci_buildpack_deps_rootfs,
      source = pkgs.gzip_src,
    },
  }
  in

  let gzip = {
    name = "gzip-%{inputs.source.version}",
    tag = "AutotoolsStageRootfs",
    config = {
      configure_args = ["--disable-nls"],
    },
    inputs = {
      _rootfs = recipe.bootstrap_toolchain_rootfs pkgs "gzip-build-rootfs" [],
      source = pkgs.gzip_src,
    },
  }
  in

  {
    include [
      gzip_gen1,
      gzip,
      gzip_src,
    ],
  }
