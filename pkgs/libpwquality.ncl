# libpwquality -- password quality checking library. A hard dependency of
# gnome-control-center (the users panel). Autotools build; the cracklib
# dictionary check and the Python bindings are off, so it needs no cracklib or
# python-cffi -- just the entropy/rule checks control-center uses. The PAM module
# is built against linux-pam.
# Configure version and hash through `pkgs.libpwquality_src`.
fun pkgs =>
  let libpwquality_src = {
    nvchecker = {
      source = "git",
      git = "https://github.com/libpwquality/libpwquality.git",
      include_regex = "libpwquality-\\d+(?:\\.\\d+)+",
      prefix = "libpwquality-",
    },
    version | default = "1.5.0",
    name = "libpwquality-src-%{version}",
    tag = "Source",
    object_hash | default = "d6919e7407be27828e3f1606c308562c2aa2497a33c156864056072b3d009d62",
    origin = {
      tag = "Http",
      url = "https://github.com/libpwquality/libpwquality/releases/download/libpwquality-%{version}/libpwquality-%{version}.tar.bz2",
    },
  }
  in

  let libpwquality = {
    name = "libpwquality-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [
        pkgs.linux_pam,
        pkgs.pkgconf,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.linux_pam,
      ],
    },
    config = {
      configure_args = [
        "--disable-static",
        "--disable-cracklib-check",
        "--disable-python-bindings",
      ],
    },
    inputs = {
      source = pkgs.libpwquality_src,
    },
  }
  in

  {
    include [
      libpwquality_src,
      libpwquality,
    ],
  }
