fun pkgs =>
  let erofs_utils_src = {
    nvchecker = {
      source = "git",
      git = "https://git.kernel.org/pub/scm/linux/kernel/git/xiang/erofs-utils.git",
      include_regex = "v\\d+(?:\\.\\d+)+",
      prefix = "v",
    },
    version | default = "1.9.4",
    name = "erofs-utils-src-%{version}",
    tag = "Source",
    object_hash | default = "7d135aa2550326a5acf20f53c518aea5a8900015ce50700044e40f818c31dd80",
    origin = {
      tag = "Http",
      url = "https://git.kernel.org/pub/scm/linux/kernel/git/xiang/erofs-utils.git/snapshot/erofs-utils-%{version}.tar.gz",
    },
  }
  in

  let erofs_utils = {
    name = "erofs-utils-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [
        # autogen.sh (the kernel.org snapshot ships no configure script) needs
        # automake and libtool on top of the default autoconf/m4; pkgconf backs
        # the PKG_CHECK_MODULES lookups. lz4, zlib, and util-linux (libuuid) are
        # linked at build time.
        pkgs.automake,
        pkgs.libtool,
        pkgs.pkgconf,
        pkgs.lz4,
        pkgs.zlib,
        pkgs.util_linux,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.lz4,
        pkgs.zlib,
        pkgs.util_linux_libs,
      ],
    },
    config = {
      # The snapshot has only configure.ac; generate configure first. autogen.sh
      # runs aclocal/autoheader/autoconf/libtoolize/automake and does not itself
      # run ./configure, so the normal Autotools configure step follows.
      pre_configure = {
        name = "autogen",
        run_as = "build-user",
        argv = ["/bin/sh", "-ec", "./autogen.sh"],
      },
      # LZ4 compression is required; zlib (deflate) and libuuid are auto-detected
      # from the build environment. The rest is off to keep the closure minimal.
      configure_args = [
        "--enable-lz4",
        "--disable-lzma",
        "--disable-fuse",
        "--without-libdeflate",
        "--without-libzstd",
        "--without-xxhash",
        "--without-selinux",
      ],
    },
    inputs = {
      source = pkgs.erofs_utils_src,
    },
  }
  in

  {
    include [
      erofs_utils_src,
      erofs_utils,
    ],
  }
