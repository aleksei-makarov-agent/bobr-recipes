fun pkgs =>
  let json_c_src = {
    nvchecker = {
      source = "git",
      git = "https://github.com/json-c/json-c.git",
      include_regex = "json-c-\\d+\\.\\d+-\\d+",
      prefix = "json-c-",
      from_pattern = "-.*",
      to_pattern = "",
    },
    version | default = "0.19",
    name = "json-c-src-%{version}",
    tag = "Source",
    object_hash | default = "37ad0249902e301bd9052bf712e511fcc6acff4ecaad4b5900aad9ce564e26de",
    origin = {
      tag = "Http",
      url = "https://s3.amazonaws.com/json-c_releases/releases/json-c-%{version}.tar.gz",
    },
  }
  in

  let json_c = {
    name = "json-c-%{inputs.source.version}",
    tag = "Cmake",
    deps = {
      build = [],
      runtime = [pkgs.c_runtime],
    },
    config = {
      cmake_args = [
        "-DCMAKE_INSTALL_LIBDIR=lib",
        "-DBUILD_STATIC_LIBS=OFF",
        "-DBUILD_APPS=OFF",
      ],
    },
    inputs = {
      source = pkgs.json_c_src,
    },
  }
  in

  {
    include [
      json_c_src,
      json_c,
    ],
  }
