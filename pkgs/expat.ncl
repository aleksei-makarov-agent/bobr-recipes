fun pkgs =>
  # Configure version and hash through pkgs.expat_src.
  let expat_src = {
    nvchecker = {
      source = "git",
      git = "https://github.com/libexpat/libexpat.git",
      include_regex = "R_\\d+_\\d+_\\d+",
      prefix = "R_",
      from_pattern = "_",
      to_pattern = ".",
    },
    version | default = "2.11.0",
    name = "expat-src-%{version}",
    tag = "Source",
    object_hash | default = "61e7614b602201c28a189dafee78f5bceaee192bbde46a930752ff09cf5542fa",
    origin =
      let release_tag = "R_" ++ std.string.replace "." "_" version in
      {
        tag = "Http",
        url = "https://github.com/libexpat/libexpat/releases/download/%{release_tag}/expat-%{version}.tar.xz",
      },
  }
  in

  let expat = {
    name = "expat-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [],
      runtime = [
        pkgs.c_runtime,
      ],
    },
    config = {
      configure_args = [
        "--disable-static",
        "--docdir=/usr/share/doc/expat-%{inputs.source.version}",
      ],
    },
    inputs = {
      source = pkgs.expat_src,
    },
  }
  in

  {
    include [
      expat,
      expat_src,
    ],
  }
