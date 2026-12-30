# libyaml -- YAML 1.1 parser/emitter (provides yaml-0.1). Pulled in as a
# dependency of AppStream (YAML metadata parsing). Plain Autotools build with no
# external dependencies.
# Configure version and hash through `pkgs.libyaml_src`.
fun pkgs =>
  let libyaml_src = {
    nvchecker = {
      source = "git",
      git = "https://github.com/yaml/libyaml.git",
      include_regex = "\\d+(?:\\.\\d+)+",
    },
    version | default = "0.2.7",
    name = "libyaml-src-%{version}",
    tag = "Source",
    object_hash | default = "0c39256b8be0fc689f5c7bfdea1bc9f3fb1fd648468fd3cc6fd375e09ffb6f13",
    origin = {
      tag = "Http",
      url = "https://github.com/yaml/libyaml/releases/download/%{version}/yaml-%{version}.tar.gz",
    },
  }
  in

  let libyaml = {
    name = "libyaml-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [
        pkgs.pkgconf,
      ],
      runtime = [
        pkgs.c_runtime,
      ],
    },
    config = {
      configure_args = [
        "--disable-static",
      ],
    },
    inputs = {
      source = pkgs.libyaml_src,
    },
  }
  in

  {
    include [
      libyaml_src,
      libyaml,
    ],
  }
