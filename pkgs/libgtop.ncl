let recipe = import "../recipe-lib.ncl" in
# libgtop -- library to obtain system/process information. gnome-control-center's
# Privacy/Usage panel links against libgtop-2.0. Autotools build against glib.
# Configure version and hash through `pkgs.libgtop_src`.
fun pkgs =>
  let series = recipe.version_prefix 2 in

  let libgtop_src = {
    # AGENTS: The historical 3.18.0 tag is not a libgtop release line.
    nvchecker = {
      source = "git",
      git = "https://gitlab.gnome.org/GNOME/libgtop.git",
      include_regex = "\\d+(?:\\.\\d+)+",
      ignored = "3.18.0",
    },
    version | default = "2.41.5",
    name = "libgtop-src-%{version}",
    tag = "Source",
    object_hash | default = "e23e58345c8cd4db99138ca4fd68ea9030f8f68f74cca9d5a88dd480e5d42482",
    origin = {
      tag = "Http",
      url = "https://download.gnome.org/sources/libgtop/%{series version}/libgtop-%{version}.tar.xz",
    },
  }
  in

  let libgtop = {
    name = "libgtop-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [
        pkgs.glib,
        pkgs.gettext,
        pkgs.pkgconf,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.glib,
      ],
    },
    config = {
      configure_args = [
        "--libdir=/usr/lib",
        "--disable-static",
        # control-center links libgtop via C and does not use the GTop typelib.
        "--disable-introspection",
      ],
    },
    inputs = {
      source = pkgs.libgtop_src,
    },
  }
  in

  {
    include [
      libgtop_src,
      libgtop
    ]
  }
