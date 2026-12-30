fun pkgs =>
  let lz4_src = {
    nvchecker = {
      source = "git",
      git = "https://github.com/lz4/lz4.git",
      include_regex = "v\\d+(?:\\.\\d+)+",
      prefix = "v",
    },
    version | default = "1.12.0",
    name = "lz4-src-%{version}",
    tag = "Source",
    object_hash | default = "90da509d3f0e5d4c6457ab1046a32c986a8e0785ab899086df1cffbcc2220954",
    origin = {
      tag = "Http",
      url = "https://github.com/lz4/lz4/releases/download/v%{version}/lz4-%{version}.tar.gz",
    },
  }
  in

  let lz4 = {
    name = "lz4-%{inputs.source.version}",
    tag = "Makefile",
    deps = {
      build = [],
      runtime = [
        pkgs.c_runtime,
      ],
    },
    config = {
      make_args = [
        "BUILD_STATIC=no",
        "PREFIX=/usr",
      ],
    },
    inputs = {
      source = pkgs.lz4_src,
    },
  }
  in

  {
    include [
      lz4_src,
      lz4,
    ],
  }
