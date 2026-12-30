# nghttp2 -- HTTP/2 C library (libnghttp2). libsoup 3 links it for HTTP/2
# support. Built library-only (--enable-lib-only), so the applications and their
# deps (libev, openssl, c-ares, jansson, ...) are skipped. Plain Autotools.
# Configure version and hash through `pkgs.nghttp2_src`.
fun pkgs =>
  let nghttp2_src = {
    nvchecker = {
      source = "git",
      git = "https://github.com/nghttp2/nghttp2.git",
      include_regex = "v\\d+(?:\\.\\d+)+",
      prefix = "v",
    },
    version | default = "1.72.0",
    name = "nghttp2-src-%{version}",
    tag = "Source",
    object_hash | default = "19c0d906518f5bdd83d15a682380c5feada51af719ba80060d0d8b770ee7ef6e",
    origin = {
      tag = "Http",
      url = "https://github.com/nghttp2/nghttp2/releases/download/v%{version}/nghttp2-%{version}.tar.xz",
    },
  }
  in

  let nghttp2 = {
    name = "nghttp2-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [pkgs.pkgconf],
      runtime = [
        pkgs.c_runtime,
      ],
    },
    config = {
      configure_args = [
        "--enable-lib-only",
        "--disable-static",
      ],
    },
    inputs = {
      source = pkgs.nghttp2_src,
    },
  }
  in

  {
    include [
      nghttp2_src,
      nghttp2,
    ],
  }
