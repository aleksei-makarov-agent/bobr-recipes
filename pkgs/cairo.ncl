fun pkgs =>
  let cairo_src = {
    nvchecker = {
      source = "git",
      git = "https://gitlab.freedesktop.org/cairo/cairo.git",
      include_regex = "\\d+\\.\\d*[02468]\\.\\d*[02468]",
    },
    version | default = "1.18.6",
    name = "cairo-src-%{version}",
    tag = "Source",
    object_hash | default = "1c767308174337a74694da0f3ec069c271452163a1ef4540964c50c301f157d4",
    origin = {
      tag = "Http",
      url = [
        "https://www.cairographics.org/releases/cairo-%{version}.tar.xz",
        "https://sources.buildroot.net/cairo/cairo-%{version}.tar.xz",
      ],
    },
  }
  in

  # Used by Weston's desktop-shell and reference clients (panel, terminal). We
  # only need the image surface + freetype/fontconfig text; X11/glib/tests off.
  let cairo = {
    name = "cairo-%{inputs.source.version}",
    tag = "Meson",
    deps = {
      build = [
        pkgs.pixman,
        pkgs.freetype,
        pkgs.fontconfig,
        pkgs.libpng,
        pkgs.zlib,
        pkgs.glib,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.pixman,
        pkgs.freetype,
        pkgs.fontconfig,
        pkgs.libpng,
        pkgs.zlib,
        pkgs.glib,
      ],
    },
    config = {
      setup_args = [
        "--buildtype=release",
        "--libdir=/usr/lib",
        "--wrap-mode=nodownload",
        "-Dtests=disabled",
        "-Dxlib=disabled",
        "-Dxcb=disabled",
        "-Dtee=disabled",
        "-Dsymbol-lookup=disabled",
        "-Dspectre=disabled",
        "-Dfreetype=enabled",
        "-Dfontconfig=enabled",
        "-Dpng=enabled",
        "-Dzlib=enabled",
        # cairo-gobject: needed by pango/GTK4. Was off for the Weston bring-up.
        "-Dglib=enabled",
      ],
    },
    inputs = {
      source = pkgs.cairo_src,
    },
  }
  in

  {
    include [
      cairo_src,
      cairo,
    ],
  }
