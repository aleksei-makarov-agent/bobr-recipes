let recipe = import "../recipe-lib.ncl" in
# libadwaita -- GNOME's GTK4 building blocks (Adwaita widgets). Needed by
# gnome-control-center and gnome-bluetooth, and provides the Adw-1 typelib.
# AdwAboutDialog reads metainfo with the bundled ministream parser.
# Introspection is on; Vala bindings, docs, tests and examples are off.
# Configure version and hash through `pkgs.libadwaita_src`.
fun pkgs =>
  let series = recipe.version_prefix 2 in

  let libadwaita_src = {
    nvchecker = {
      source = "git",
      git = "https://gitlab.gnome.org/GNOME/libadwaita.git",
      include_regex = "\\d+\\.\\d+\\.(?!9\\d)\\d+",
    },
    version | default = "1.10.0",
    name = "libadwaita-src-%{version}",
    tag = "Source",
    object_hash | default = "b1bf56239269d101a6391ad4553c910eff9cc6170b803916405477ef60a66c84",
    origin = {
      tag = "Http",
      url = "https://download.gnome.org/sources/libadwaita/%{series version}/libadwaita-%{version}.tar.xz",
    },
  }
  in

  let libadwaita = {
    name = "libadwaita-%{inputs.source.version}",
    tag = "Meson",
    deps = {
      build = [
        pkgs.glib,
        pkgs.gtk4,
        pkgs.fribidi,
        pkgs.sassc,
        pkgs.gobject_introspection,
        pkgs.python,
        pkgs.gettext,
        pkgs.pkgconf,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.glib,
        pkgs.gtk4,
        pkgs.fribidi,
      ],
    },
    config = {
      setup_args = [
        "--buildtype=release",
        "--libdir=/usr/lib",
        "-Dintrospection=enabled",
        "-Dvapi=false",
        "-Ddocumentation=false",
        "-Dtests=false",
        "-Dexamples=false",
      ],
    },
    inputs = {
      source = pkgs.libadwaita_src,
    },
  }
  in

  {
    include [
      libadwaita_src,
      libadwaita,
    ],
  }
