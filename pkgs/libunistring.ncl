# libunistring -- Unicode string library. A dependency of GnuTLS (used as the
# system unistring rather than GnuTLS's bundled copy). Autotools build.
# Configure version and hash through `pkgs.libunistring_src`.
fun pkgs =>
  let libunistring_src = {
    nvchecker = {
      source = "git",
      git = "https://git.savannah.gnu.org/git/libunistring.git",
      include_regex = "v\\d+(?:\\.\\d+)+",
      prefix = "v",
    },
    version | default = "1.5",
    name = "libunistring-src-%{version}",
    tag = "Source",
    object_hash | default = "fe89007a8a414ae4790b816b86859e877d3ab135db3c37f06541ff7e85ac344b",
    origin = {
      tag = "Http",
      url = [
        "https://ftp.gnu.org/gnu/libunistring/libunistring-%{version}.tar.xz",
        "https://mirrors.kernel.org/gnu/libunistring/libunistring-%{version}.tar.xz",
      ],
    },
  }
  in

  let libunistring = {
    name = "libunistring-%{inputs.source.version}",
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
      ],
    },
    inputs = {
      source = pkgs.libunistring_src,
    },
  }
  in

  {
    include [
      libunistring_src,
      libunistring
    ]
  }
