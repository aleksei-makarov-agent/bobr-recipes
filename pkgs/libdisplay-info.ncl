fun pkgs =>
  let libdisplay_info_src = {
    nvchecker = {
      source = "git",
      git = "https://gitlab.freedesktop.org/emersion/libdisplay-info.git",
      include_regex = "\\d+(?:\\.\\d+)+",
    },
    version | default = "0.4.0",
    name = "libdisplay-info-src-%{version}",
    tag = "Source",
    object_hash | default = "43b180baa143e2035654759d84e2b2f5ee77d5fe817c423838c7fe59c0d68459",
    origin = {
      tag = "Http",
      url = "https://gitlab.freedesktop.org/emersion/libdisplay-info/-/releases/%{version}/downloads/libdisplay-info-%{version}.tar.xz",
    },
  }
  in

  # EDID / DisplayID parsing library, required by weston 15's DRM backend.
  # At build time it reads hwdata's pnp.ids to generate a vendor-name table.
  let libdisplay_info = {
    name = "libdisplay-info-%{inputs.source.version}",
    tag = "Meson",
    deps = {
      build = [
        pkgs.hwdata,
      ],
      runtime = [
        pkgs.c_runtime,
      ],
    },
    config = {
      setup_args = [
        "--buildtype=release",
        "--libdir=/usr/lib",
      ],
    },
    inputs = {
      source = pkgs.libdisplay_info_src,
    },
  }
  in

  {
    include [
      libdisplay_info_src,
      libdisplay_info,
    ],
  }
