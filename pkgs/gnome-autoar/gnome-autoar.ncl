fun pkgs =>
  let gnome_autoar_src = {
    # AGENTS: Pin a main snapshot (Meson 0.6.0, not a release). Autoar 0.5.2
    # loses async signal return values (#42). Switch back to a stable release
    # once it includes e306d239.
    version | default = "ed5ac29babba0dec00d9de3e826bb48706bcbd76",
    name = "gnome-autoar-src-%{version}",
    tag = "Source",
    object_hash | default = "edc9addc620e8f21cfab4281abdbb71fffce98282ceb98597a48909fdeea1318",
    origin = {
      tag = "Http",
      url = "https://gitlab.gnome.org/GNOME/gnome-autoar/-/archive/%{version}/gnome-autoar-%{version}.tar.gz",
    },
  }
  in

  let gnome_autoar = {
    name = "gnome-autoar-%{inputs.source.version}",
    tag = "Meson",
    deps = {
      build = [
        pkgs.glib,
        pkgs.libarchive,
        pkgs.gobject_introspection,
        pkgs.python,
        pkgs.pkgconf,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.glib,
        pkgs.libarchive,
      ],
    },
    config = {
      setup_args = [
        "--buildtype=release",
        "--libdir=/usr/lib",
        "-Dintrospection=enabled",
      ],
    },
    inputs = {
      source = pkgs.gnome_autoar_src,
    },
  }
  in

  {
    include [
      gnome_autoar_src,
      gnome_autoar,
    ],
  }
