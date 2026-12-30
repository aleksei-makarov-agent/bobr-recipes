fun pkgs =>
  let libarchive_src = {
    nvchecker = {
      source = "git",
      git = "https://github.com/libarchive/libarchive.git",
      include_regex = "v\\d+(?:\\.\\d+)+",
      prefix = "v",
    },
    version | default = "3.8.12",
    name = "libarchive-src-%{version}",
    tag = "Source",
    object_hash | default = "eee4c0cd98fd69ca77fa1d8aaca8fc5ecbb93551f3f577ab4fa81cee86faa950",
    origin = {
      tag = "Http",
      url = "https://github.com/libarchive/libarchive/releases/download/v%{version}/libarchive-%{version}.tar.xz",
    },
  }
  in

  let libarchive = {
    name = "libarchive-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [
        pkgs.zlib,
        pkgs.bzip2,
        pkgs.xz,
        pkgs.zstd,
        pkgs.lz4,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.zlib,
        pkgs.bzip2,
        pkgs.xz_libs,
        pkgs.zstd,
        pkgs.lz4,
      ],
    },
    config = {
      # AGENTS: Autoar uses the library, not the BSD command-line tools.
      configure_args = [
        "--disable-static",
        # AGENTS: configure adds libcrypto to Requires.private even when
        # detection fails. Shell needs ZIP extraction, not mtree/XAR hashes.
        "--without-openssl",
        "--disable-bsdtar",
        "--disable-bsdcpio",
        "--disable-bsdcat",
        "--disable-bsdunzip",
      ],
    },
    inputs = {
      source = pkgs.libarchive_src,
    },
  }
  in

  {
    include [
      libarchive_src,
      libarchive,
    ],
  }
