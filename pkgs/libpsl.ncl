# libpsl -- Public Suffix List library. libsoup 3 uses it for cookie-domain
# (public-suffix) checks. Meson build. Built without an IDNA runtime backend
# (-Druntime=no), so it pulls neither libidn2 nor ICU; the suffix list is
# embedded (builtin). python generates the DAFSA lookup table from the bundled
# list.
# Configure version and hash through `pkgs.libpsl_src`.
fun pkgs =>
  let libpsl_src = {
    nvchecker = {
      source = "git",
      git = "https://github.com/rockdaboot/libpsl.git",
      include_regex = "\\d+(?:\\.\\d+)+",
    },
    version | default = "0.23.3",
    name = "libpsl-src-%{version}",
    tag = "Source",
    object_hash | default = "93941f85a1e7bd593fa94f299233cb5dfc91cd144fd9a78a6ceb75001c5b03be",
    origin = {
      tag = "Http",
      url = "https://github.com/rockdaboot/libpsl/releases/download/%{version}/libpsl-%{version}.tar.gz",
    },
  }
  in

  let libpsl = {
    name = "libpsl-%{inputs.source.version}",
    tag = "Meson",
    deps = {
      build = [
        pkgs.python,
      ],
      runtime = [
        pkgs.c_runtime,
      ],
    },
    config = {
      setup_args = [
        "--buildtype=release",
        "--libdir=/usr/lib",
        "-Druntime=no",
        "-Dtests=false",
      ],
    },
    inputs = {
      source = pkgs.libpsl_src,
    },
  }
  in

  {
    include [
      libpsl_src,
      libpsl,
    ],
  }
