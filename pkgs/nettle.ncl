# nettle -- low-level cryptographic library (libnettle + libhogweed). The
# crypto backend GnuTLS builds on. Autotools; libhogweed needs GMP. The 3.10
# series is the one GnuTLS 3.8.x targets.
# Configure version and hash through `pkgs.nettle_src`.
fun pkgs =>
  let nettle_src = {
    nvchecker = {
      source = "regex",
      url = "https://ftp.gnu.org/gnu/nettle/",
      regex = "(?<![\\w.-])nettle-(\\d+(?:\\.\\d+)+)\\.tar\\.(?:gz|bz2|xz)",
    },
    version | default = "4.0",
    name = "nettle-src-%{version}",
    tag = "Source",
    object_hash | default = "3addbc00da01846b232fb3bc453538ea5468da43033f21bb345cb1e9073f5094",
    origin = {
      tag = "Http",
      url = [
        "https://ftp.gnu.org/gnu/nettle/nettle-%{version}.tar.gz",
        "https://mirrors.kernel.org/gnu/nettle/nettle-%{version}.tar.gz",
      ],
    },
  }
  in

  let nettle = {
    name = "nettle-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [
        pkgs.gmp,
        pkgs.pkgconf,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.gmp,
      ],
    },
    config = {
      configure_args = [
        "--libdir=/usr/lib",
        "--disable-static",
        "--disable-documentation",
      ],
    },
    inputs = {
      source = pkgs.nettle_src,
    },
  }
  in

  {
    include [
      nettle_src,
      nettle
    ]
  }
