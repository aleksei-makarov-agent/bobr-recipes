# libtirpc -- transport-independent RPC library (the SunRPC implementation that
# glibc no longer ships). A dependency of Samba. Autotools build; GSSAPI/Kerberos
# support is off.
# Configure version and hash through `pkgs.libtirpc_src`.
fun pkgs =>
  let libtirpc_src = {
    nvchecker = {
      source = "regex",
      url = "https://sourceforge.net/projects/libtirpc/best_release.json",
      regex = "libtirpc-([0-9.]+)\\.tar\\.bz2",
    },
    version | default = "1.3.8",
    name = "libtirpc-src-%{version}",
    tag = "Source",
    object_hash | default = "8839959bfcc7a0f4c609d8e4f53f1c67ae33de23775ec35beb39ff15adf11920",
    origin = {
      tag = "Http",
      url = "https://downloads.sourceforge.net/project/libtirpc/libtirpc/%{version}/libtirpc-%{version}.tar.bz2",
    },
  }
  in

  let libtirpc = {
    name = "libtirpc-%{inputs.source.version}",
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
        "--libdir=/usr/lib",
        "--disable-static",
        "--disable-gssapi",
      ],
    },
    inputs = {
      source = pkgs.libtirpc_src,
    },
  }
  in

  {
    include [
      libtirpc_src,
      libtirpc
    ]
  }
