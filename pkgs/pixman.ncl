fun pkgs =>
  let pixman_src = {
    nvchecker = {
      source = "git",
      git = "https://gitlab.freedesktop.org/pixman/pixman.git",
      include_regex = "pixman-\\d+(?:\\.\\d+)+",
      prefix = "pixman-",
    },
    version | default = "0.46.4",
    name = "pixman-src-%{version}",
    tag = "Source",
    object_hash | default = "d09c44ebc3bd5bee7021c79f922fe8fb2fb57f7320f55e97ff9914d2346a591c",
    origin = {
      tag = "Http",
      url = [
        "https://www.cairographics.org/releases/pixman-%{version}.tar.gz",
        "https://downloads.yoctoproject.org/mirror/sources/pixman-%{version}.tar.gz",
      ],
    },
  }
  in

  let pixman = {
    name = "pixman-%{inputs.source.version}",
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
        "-Dtests=disabled",
        "-Ddemos=disabled",
        "-Dgtk=disabled",
      ],
    },
    inputs = {
      source = pkgs.pixman_src,
    },
  }
  in

  {
    include [
      pixman_src,
      pixman,
    ],
  }
