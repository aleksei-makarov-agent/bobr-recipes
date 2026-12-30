# libical -- reference iCalendar library. evolution-data-server needs the
# libical-glib GObject bindings (built here with introspection). CMake project,
# built with the Cmake builder. Shared library only; docs, tests and the vala
# bindings are off. ICU provides RSCALE (non-Gregorian calendar) support; perl
# drives libical's code generation.
# Configure version and hash through `pkgs.libical_src`.
fun pkgs =>
  let libical_src = {
    nvchecker = {
      source = "git",
      git = "https://github.com/libical/libical.git",
      include_regex = "v\\d+(?:\\.\\d+)+",
      prefix = "v",
    },
    version | default = "4.0.9",
    name = "libical-src-%{version}",
    tag = "Source",
    object_hash | default = "7f3769bc420694630b81bd0a49a7031efabaca78d6b797afd276ab8f045b1e58",
    origin = {
      tag = "Http",
      url = "https://github.com/libical/libical/releases/download/v%{version}/libical-%{version}.tar.gz",
    },
  }
  in

  let libical = {
    name = "libical-%{inputs.source.version}",
    tag = "Cmake",
    deps = {
      build = [
        pkgs.glib,
        pkgs.libxml2,
        pkgs.gobject_introspection,
        # g-ir-scanner imports distutils (gone in 3.13); setuptools provides it.
        pkgs.python_setuptools,
        pkgs.icu,
        pkgs.perl,
        pkgs.python,
        pkgs.pkgconf,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.glib,
        pkgs.libxml2,
        pkgs.icu,
      ],
    },
    config = {
      cmake_args = [
        "-DCMAKE_INSTALL_LIBDIR=lib",
        "-DLIBICAL_STATIC=False",
        "-DLIBICAL_GLIB=True",
        "-DLIBICAL_GOBJECT_INTROSPECTION=True",
        "-DLIBICAL_GLIB_VAPI=False",
        "-DLIBICAL_BUILD_DOCS=False",
        "-DLIBICAL_GLIB_BUILD_DOCS=False",
        "-DLIBICAL_CXX_BINDINGS=False",
        "-DLIBICAL_JAVA_BINDINGS=False",
        "-DLIBICAL_BUILD_TESTING=False",
      ],
    },
    inputs = {
      source = pkgs.libical_src,
    },
  }
  in

  {
    include [
      libical_src,
      libical,
    ],
  }
