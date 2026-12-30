fun pkgs =>
  let less_src = {
    nvchecker = {
      source = "regex",
      url = "https://www.greenwoodsoftware.com/less/",
      regex = "The current released version is less-(\\d+)\\.",
    },
    version | default = "710",
    name = "less-src-%{version}",
    tag = "Source",
    object_hash | default = "d1008fb78dcae1323ddab664bcb352a61f022b1b131bd8018548e021d975ec7a",
    origin = {
      tag = "Http",
      url = "https://www.greenwoodsoftware.com/less/less-%{version}.tar.gz",
    },
  }
  in

  let less = {
    name = "less-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [
        pkgs.ncurses,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.ncurses_libs,
      ],
    },
    config = {
      configure_args = [
        "--sysconfdir=/etc",
      ],
    },
    inputs = {
      source = pkgs.less_src,
    },
  }
  in

  {
    include [
      less_src,
      less,
    ],
  }
