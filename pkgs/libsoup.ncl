let recipe = import "../recipe-lib.ncl" in
# libsoup 3 -- GNOME HTTP client/server library. evolution-data-server uses it
# for its HTTP-based backends. Meson build. HTTP/2 via nghttp2, public-suffix
# checks via libpsl, cookie storage via sqlite, gzip via zlib. Brotli, GSSAPI,
# NTLM, sysprof, vala and docs are off. tls_check is off: glib-networking is not
# needed at compile time (it is a runtime dependency for TLS).
# Configure version and hash through `pkgs.libsoup_src`.
let series = recipe.version_prefix 2 in

fun pkgs =>
  let libsoup_src = {
    nvchecker = {
      source = "git",
      git = "https://gitlab.gnome.org/GNOME/libsoup.git",
      include_regex = "\\d+\\.\\d*[02468]\\.\\d+",
    },
    version | default = "3.8.2",
    name = "libsoup-src-%{version}",
    tag = "Source",
    object_hash | default = "9e15633566bf262f052a7cd5b873538df83477b966ac5c7ca9705b2d0bad9570",
    origin = {
      tag = "Http",
      url = "https://download.gnome.org/sources/libsoup/%{series version}/libsoup-%{version}.tar.xz",
    },
  }
  in

  let libsoup = {
    name = "libsoup-%{inputs.source.version}",
    tag = "Meson",
    deps = {
      build = [
        pkgs.glib,
        pkgs.sqlite,
        pkgs.libpsl,
        pkgs.nghttp2,
        pkgs.zlib,
        pkgs.gobject_introspection,
        pkgs.gettext,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.glib,
        pkgs.sqlite,
        pkgs.libpsl,
        pkgs.nghttp2,
        pkgs.zlib,
      ],
    },
    config = {
      setup_args = [
        "--buildtype=release",
        "--libdir=/usr/lib",
        "-Dbrotli=disabled",
        "-Dgssapi=disabled",
        "-Dntlm=disabled",
        "-Dsysprof=disabled",
        "-Dtls_check=false",
        "-Dvapi=disabled",
        "-Ddocs=disabled",
        "-Dtests=false",
      ],
    },
    inputs = {
      source = pkgs.libsoup_src,
    },
  }
  in

  {
    include [
      libsoup_src,
      libsoup,
    ],
  }
