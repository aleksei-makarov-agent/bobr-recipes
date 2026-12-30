fun pkgs =>
  let wayland_protocols_src = {
    nvchecker = {
      source = "git",
      git = "https://gitlab.freedesktop.org/wayland/wayland-protocols.git",
      include_regex = "\\d+(?:\\.\\d+)+",
    },
    version | default = "1.50",
    name = "wayland-protocols-src-%{version}",
    tag = "Source",
    object_hash | default = "4460c20cfcf68b994a5ee206ed15fc19ad312f16c96075186e83b0e3f4aa48a5",
    origin = {
      tag = "Http",
      url = "https://gitlab.freedesktop.org/wayland/wayland-protocols/-/releases/%{version}/downloads/wayland-protocols-%{version}.tar.xz",
    },
  }
  in

  # Protocol XML + pkg-config data only (no libraries). Needs wayland-scanner
  # from wayland at build time.
  let wayland_protocols = {
    name = "wayland-protocols-%{inputs.source.version}",
    tag = "Meson",
    deps = {
      build = [
        pkgs.wayland,
      ],
      runtime = [],
    },
    config = {
      setup_args = [
        "--buildtype=release",
        "-Dtests=false",
      ],
    },
    inputs = {
      source = pkgs.wayland_protocols_src,
    },
  }
  in

  {
    include [
      wayland_protocols_src,
      wayland_protocols,
    ],
  }
