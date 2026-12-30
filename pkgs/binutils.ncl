let recipe = import "../recipe-lib.ncl" in

fun pkgs =>
  let binutils_src = {
    nvchecker = {
      source = "regex",
      url = "https://sourceware.org/pub/binutils/releases/",
      regex = "(?<![\\w.-])binutils-(\\d+(?:\\.\\d+)+)\\.tar\\.(?:gz|bz2|xz)",
    },
    version | default = "2.47",
    name = "binutils-src-%{version}",
    tag = "Source",
    object_hash | default = "154ab23b60070e8f27013c22977f1129425d67d1e8acd6e13010e617811e4cff",
    origin = {
      tag = "Http",
      url = [
        "https://sourceware.org/pub/binutils/releases/binutils-%{version}.tar.xz",
        "https://mirrors.kernel.org/gnu/binutils/binutils-%{version}.tar.xz",
      ],
    },
  }
  in

  let binutils_gen1 = {
    name = "binutils-gen1-%{inputs.source.version}",
    tag = "AutotoolsStageRootfs",
    config = {
      configure_args = [
        "--libdir=/usr/lib",
        "--disable-nls",
        "--without-zstd",
        "--enable-gprofng=no",
        "--disable-werror",
        "--enable-new-dtags",
        "--enable-default-hash-style=gnu",
        "--enable-deterministic-archives",
      ],
    },
    inputs = {
      _rootfs = pkgs.oci_buildpack_deps_rootfs,
      source = pkgs.binutils_src,
    },
  }
  in

  let binutils = {
    name = "binutils-%{inputs.source.version}",
    tag = "AutotoolsStageRootfs",
    config = {
      configure_args = [
        "--libdir=/usr/lib",
        "--enable-shared",
        "--enable-64-bit-bfd",
        "--enable-new-dtags",
        "--enable-default-hash-style=gnu",
        "--enable-deterministic-archives",
        "--disable-nls",
        "--disable-werror",
        "--disable-gprofng",
        "--without-zstd",
      ],
    },
    inputs = {
      _rootfs = recipe.gen1_toolchain_rootfs pkgs "binutils-build-rootfs" [],
      source = pkgs.binutils_src,
    },
  }
  in

  {
    include [
      binutils_src,
      binutils_gen1,
      binutils,
    ],
  }
