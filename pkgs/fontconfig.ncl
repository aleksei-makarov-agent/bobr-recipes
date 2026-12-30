fun pkgs =>
  let fontconfig_src = {
    nvchecker = {
      source = "git",
      git = "https://gitlab.freedesktop.org/fontconfig/fontconfig.git",
      include_regex = "\\d+(?:\\.\\d+)+",
    },
    version | default = "2.19.0",
    name = "fontconfig-src-%{version}",
    tag = "Source",
    object_hash | default = "726aa8ef573c08ae3a721ed537dea45070bd23f531b369a5b65034f4e3553227",
    origin = {
      tag = "Http",
      url = [
        "https://gitlab.freedesktop.org/api/v4/projects/890/packages/generic/fontconfig/%{version}/fontconfig-%{version}.tar.xz",
        "https://sources.buildroot.net/fontconfig/fontconfig-%{version}.tar.xz",
      ],
    },
  }
  in

  let fontconfig = {
    name = "fontconfig-%{inputs.source.version}",
    tag = "Meson",
    deps = {
      build = [
        pkgs.freetype,
        pkgs.expat,
        pkgs.gperf,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.freetype,
        pkgs.expat,
      ],
    },
    config = {
      setup_args = [
        "--buildtype=release",
        "--libdir=/usr/lib",
        "-Ddoc=disabled",
        "-Dtests=disabled",
      ],
    },
    inputs = {
      source = pkgs.fontconfig_src,
    },
  }
  in

  {
    include [
      fontconfig_src,
      fontconfig,
    ],
  }
