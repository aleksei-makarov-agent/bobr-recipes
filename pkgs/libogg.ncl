# libogg -- reference implementation of the Ogg container format. Pulled in only
# as a dependency of libvorbis (and thus libcanberra, gnome-settings-daemon's
# sound backend). Plain Autotools build with no external dependencies.
# Configure version and hash through `pkgs.libogg_src`.
fun pkgs =>
  let libogg_src = {
    nvchecker = {
      source = "git",
      git = "https://github.com/xiph/ogg.git",
      include_regex = "v\\d+(?:\\.\\d+)+",
      prefix = "v",
    },
    version | default = "1.3.6",
    name = "libogg-src-%{version}",
    tag = "Source",
    object_hash | default = "5c8253428e181840cd20d41f3ca16557a9cc04bad4a3d04cce84808677fa1061",
    origin = {
      tag = "Http",
      url = "https://downloads.xiph.org/releases/ogg/libogg-%{version}.tar.xz",
    },
  }
  in

  let libogg = {
    name = "libogg-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [
        pkgs.pkgconf,
      ],
      runtime = [
        pkgs.c_runtime,
      ],
    },
    config = {
      configure_args = [
        "--disable-static",
      ],
    },
    inputs = {
      source = pkgs.libogg_src,
    },
  }
  in

  {
    include [
      libogg_src,
      libogg,
    ],
  }
