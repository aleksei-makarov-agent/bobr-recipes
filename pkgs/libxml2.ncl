let recipe = import "../recipe-lib.ncl" in
# libxml2 -- XML parser, needed by shared-mime-info (and later gnome-desktop
# and other GNOME bits). `version`/`source_object_hash` are node fields (overridable), as
# in linux.ncl.
let branch = recipe.version_prefix 2 in

fun pkgs =>
  let libxml2_src = {
    nvchecker = {
      source = "git",
      git = "https://gitlab.gnome.org/GNOME/libxml2.git",
      include_regex = "v\\d+(?:\\.\\d+)+",
      prefix = "v",
    },
    version | default = "2.15.4",
    name = "libxml2-src-%{version}",
    tag = "Source",
    object_hash | default = "98087fd181d9070724f3fbc65c7377db03038eb92bd882374daff44940138821",
    origin = {
      tag = "Http",
      url = "https://download.gnome.org/sources/libxml2/%{branch version}/libxml2-%{version}.tar.xz",
    },
  }
  in

  let libxml2 = {
    name = "libxml2-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [
        pkgs.zlib,
        pkgs.pkgconf,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.zlib,
      ],
    },
    config = {
      configure_args = [
        "--without-python",
        "--with-zlib",
        "--disable-static",
      ],
    },
    inputs = {
      source = pkgs.libxml2_src,
    },
  }
  in

  {
    include [
      libxml2_src,
      libxml2,
    ],
  }
