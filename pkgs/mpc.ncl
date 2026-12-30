fun pkgs =>
  # Configure version and hash through pkgs.mpc_src.
  let mpc_src = {
    nvchecker = {
      source = "regex",
      url = "https://ftp.gnu.org/gnu/mpc/",
      regex = "(?<![\\w.-])mpc-(\\d+(?:\\.\\d+)+)\\.tar\\.(?:gz|bz2|xz)",
    },
    version | default = "1.4.1",
    name = "mpc-src-%{version}",
    tag = "Source",
    object_hash | default = "91204cd32f164bd3b7c992d4a6a8ce6519511aadab30f78b6982d0bf8d73e931",
    origin = {
      tag = "Http",
      url = [
        "https://ftp.gnu.org/gnu/mpc/mpc-%{version}.tar.xz",
        "https://mirrors.kernel.org/gnu/mpc/mpc-%{version}.tar.xz",
      ],
    },
  }
  in

  let mpc = {
    name = "mpc-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [
        pkgs.gmp,
        pkgs.mpfr,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.gmp,
        pkgs.mpfr,
      ],
    },
    config = {
      configure_args = [
        "--disable-static",
        "--docdir=/usr/share/doc/mpc-%{inputs.source.version}",
      ],
    },
    inputs = {
      source = pkgs.mpc_src,
    },
  }
  in

  {
    include [
      mpc,
      mpc_src,
    ],
  }
