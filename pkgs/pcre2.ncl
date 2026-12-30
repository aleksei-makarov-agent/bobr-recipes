# PCRE2 (Perl-compatible regular expressions, v2). GLib 2.x hard-requires it
# (the bundled PCRE was removed).
# Configure version and hash through `pkgs.pcre2_src`.
fun pkgs =>
  let pcre2_src = {
    nvchecker = {
      source = "git",
      git = "https://github.com/PCRE2Project/pcre2.git",
      include_regex = "pcre2-\\d+(?:\\.\\d+)+",
      prefix = "pcre2-",
    },
    version | default = "10.50",
    name = "pcre2-src-%{version}",
    tag = "Source",
    object_hash | default = "7fab184d17d8f24f52deb4eb3782af7484541913cbc75295c5d292b1cf9e1a1d",
    origin = {
      tag = "Http",
      url = "https://github.com/PCRE2Project/pcre2/releases/download/pcre2-%{version}/pcre2-%{version}.tar.bz2",
    },
  }
  in

  let pcre2 = {
    name = "pcre2-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [],
      runtime = [
        pkgs.c_runtime,
      ],
    },
    config = {
      configure_args = [
        "--enable-unicode",
        "--enable-jit",
        "--disable-static",
      ],
    },
    inputs = {
      source = pkgs.pcre2_src,
    },
  }
  in

  {
    include [
      pcre2_src,
      pcre2,
    ],
  }
