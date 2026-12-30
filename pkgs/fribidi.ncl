# fribidi -- Unicode bidirectional algorithm, used by pango.
# Configure version and hash through `pkgs.fribidi_src`.
fun pkgs =>
  let fribidi_src = {
    nvchecker = {
      source = "git",
      git = "https://github.com/fribidi/fribidi.git",
      include_regex = "v\\d+(?:\\.\\d+)+",
      prefix = "v",
    },
    version | default = "1.0.18",
    name = "fribidi-src-%{version}",
    tag = "Source",
    object_hash | default = "1de5e8073d035388b71d0b2d452b1da1f8caeea8a7702997b401fe1b6250727f",
    origin = {
      tag = "Http",
      url = "https://github.com/fribidi/fribidi/releases/download/v%{version}/fribidi-%{version}.tar.xz",
    },
  }
  in

  let fribidi = {
    name = "fribidi-%{inputs.source.version}",
    tag = "Meson",
    deps = {
      build = [],
      runtime = [
        pkgs.c_runtime,
      ],
    },
    config = {
      setup_args = [
        "--buildtype=release",
        "--libdir=/usr/lib",
        "-Ddocs=false",
        "-Dtests=false",
      ],
    },
    inputs = {
      source = pkgs.fribidi_src,
    },
  }
  in

  {
    include [
      fribidi_src,
      fribidi,
    ],
  }
