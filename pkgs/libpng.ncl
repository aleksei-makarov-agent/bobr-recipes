fun pkgs =>
  let libpng_src = {
    nvchecker = {
      source = "git",
      git = "https://github.com/pnggroup/libpng.git",
      include_regex = "v\\d+(?:\\.\\d+)+",
      prefix = "v",
    },
    version | default = "1.6.59",
    name = "libpng-src-%{version}",
    tag = "Source",
    object_hash | default = "d80dd2a38a37f803cb9b6ac7b14bd6e74ddc3b654780a8380bdf93523fdb4389",
    origin = {
      tag = "Http",
      # Canonical SourceForge project path (+ /download fallback), matching the
      # other SF-hosted recipes. The short download.sourceforge.net/libpng/ form
      # goes through an extra HTML redirect the downloader can save by mistake.
      url = [
        "https://downloads.sourceforge.net/project/libpng/libpng16/%{version}/libpng-%{version}.tar.xz",
        "https://sourceforge.net/projects/libpng/files/libpng16/%{version}/libpng-%{version}.tar.xz/download",
      ],
    },
  }
  in

  let libpng = {
    name = "libpng-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [
        pkgs.zlib,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.zlib,
      ],
    },
    config = {
      configure_args = [
        "--disable-static",
      ],
      # `make install` only lays down libpng16.pc; add the unversioned
      # libpng.pc symlink so `pkg-config libpng` (used by freetype/cairo)
      # resolves without falling back to a WrapDB download.
      post_install = {
        name = "libpng_pc_symlink",
        run_as = "root",
        argv = [
          "/bin/sh",
          "-ec",
          "ln -sfv libpng16.pc \"/usr/lib/pkgconfig/libpng.pc\"",
        ],
      },
    },
    inputs = {
      source = pkgs.libpng_src,
    },
  }
  in

  {
    include [
      libpng_src,
      libpng,
    ],
  }
