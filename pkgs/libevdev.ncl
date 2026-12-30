fun pkgs =>
  let libevdev_src = {
    nvchecker = {
      source = "git",
      git = "https://gitlab.freedesktop.org/libevdev/libevdev.git",
      include_regex = "libevdev-\\d+(?:\\.\\d+)+",
      prefix = "libevdev-",
    },
    version | default = "1.14.0",
    name = "libevdev-src-%{version}",
    tag = "Source",
    object_hash | default = "5a0966c7110648665983848bad696c7acba614a2160d2865d535397101007332",
    origin = {
      tag = "Http",
      url = [
        "https://www.freedesktop.org/software/libevdev/libevdev-%{version}.tar.xz",
        "https://downloads.yoctoproject.org/mirror/sources/libevdev-%{version}.tar.xz",
      ],
    },
  }
  in

  let libevdev = {
    name = "libevdev-%{inputs.source.version}",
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
        "-Ddocumentation=disabled",
      ],
    },
    inputs = {
      source = pkgs.libevdev_src,
    },
  }
  in

  {
    include [
      libevdev_src,
      libevdev,
    ],
  }
