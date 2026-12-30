# libgpg-error -- the common error-code library the GnuPG stack builds on.
# libgcrypt (and thus gcr, which gnome-shell links) needs it. Plain Autotools.
# Configure version and hash through `pkgs.libgpg_error_src`.
fun pkgs =>
  let libgpg_error_src = {
    nvchecker = {
      source = "regex",
      url = "https://gnupg.org/ftp/gcrypt/libgpg-error/",
      regex = "(?<![\\w.-])libgpg-error-(\\d+(?:\\.\\d+)+)\\.tar\\.(?:gz|bz2|xz)",
    },
    version | default = "1.62",
    name = "libgpg-error-src-%{version}",
    tag = "Source",
    object_hash | default = "d83366a8b18ed79fcd8225bf5711bf7091edde40728b6a490b8ad0a7c012efd7",
    origin = {
      tag = "Http",
      url = "https://gnupg.org/ftp/gcrypt/libgpg-error/libgpg-error-%{version}.tar.bz2",
    },
  }
  in

  let libgpg_error = {
    name = "libgpg-error-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [
        pkgs.gettext,
      ],
      runtime = [
        pkgs.c_runtime,
      ],
    },
    config = {
      configure_args = [
        "--disable-static",
        "--disable-doc",
        "--disable-tests",
      ],
    },
    inputs = {
      source = pkgs.libgpg_error_src,
    },
  }
  in

  {
    include [
      libgpg_error_src,
      libgpg_error,
    ],
  }
