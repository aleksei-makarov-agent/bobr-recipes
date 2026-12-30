fun pkgs =>
  let wayland_src = {
    nvchecker = {
      source = "git",
      git = "https://gitlab.freedesktop.org/wayland/wayland.git",
      include_regex = "\\d+\\.\\d+\\.(?!9\\d)\\d+",
    },
    version | default = "1.26.0",
    name = "wayland-src-%{version}",
    tag = "Source",
    object_hash | default = "64176eaa46e4969903e286f8e5ef8331affc17fdf03ac9b58381d2b23162b7a3",
    origin = {
      tag = "Http",
      url = "https://gitlab.freedesktop.org/wayland/wayland/-/releases/%{version}/downloads/wayland-%{version}.tar.xz",
    },
  }
  in

  # Core Wayland: libwayland-{client,server,cursor,egl} + the wayland-scanner
  # build tool. dtd_validation off avoids a libxml2 build dependency.
  let wayland = {
    name = "wayland-%{inputs.source.version}",
    tag = "Meson",
    deps = {
      build = [
        pkgs.libffi,
        pkgs.expat,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.libffi,
        pkgs.expat,
      ],
    },
    config = {
      setup_args = [
        "--buildtype=release",
        "--libdir=/usr/lib",
        "-Ddocumentation=false",
        "-Dtests=false",
        "-Ddtd_validation=false",
      ],
    },
    inputs = {
      source = pkgs.wayland_src,
    },
  }
  in

  {
    include [
      wayland_src,
      wayland,
    ],
  }
