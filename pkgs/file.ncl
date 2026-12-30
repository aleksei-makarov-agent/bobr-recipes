fun pkgs =>
  let file_src = {
    nvchecker = {
      source = "git",
      git = "https://github.com/file/file.git",
      include_regex = "FILE\\d+_\\d+",
      prefix = "FILE",
      from_pattern = "_",
      to_pattern = ".",
    },
    version | default = "5.48",
    name = "file-src-%{version}",
    tag = "Source",
    object_hash | default = "ed14656883b23a364b4057c05595d93252da9bc473d30106519519d0da141283",
    origin = {
      tag = "Http",
      url = "https://astron.com/pub/file/file-%{version}.tar.gz",
    },
  }
  in

  let file = {
    name = "file-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      # file's configure auto-links compression libs when their headers are
      # present: bzip2 and xz(lzma) come from the native toolchain, but zlib must
      # be added so libmagic keeps gzip support (system_rootfs_2 provided zlib).
      build = [
        pkgs.zlib,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.zlib,
        pkgs.xz_libs,
        pkgs.bzip2,
      ],
    },
    config = {
      configure_args = [],
    },
    inputs = {
      source = pkgs.file_src,
    },
  }
  in

  {
    include [
      file_src,
      file,
    ],
  }
