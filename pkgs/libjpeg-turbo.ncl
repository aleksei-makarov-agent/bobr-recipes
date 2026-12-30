# libjpeg-turbo -- JPEG codec, needed by gdk-pixbuf. CMake-only (3.x dropped
# autotools), built with the Cmake builder. SIMD is off to avoid a nasm build
# dep.
# Configure version and hash through `pkgs.libjpeg_turbo_src`.
fun pkgs =>
  let libjpeg_turbo_src = {
    nvchecker = {
      source = "git",
      git = "https://github.com/libjpeg-turbo/libjpeg-turbo.git",
      include_regex = "\\d+\\.(?!9\\d\\.)\\d+\\.(?!9\\d)\\d+",
    },
    version | default = "3.2.2",
    name = "libjpeg-turbo-src-%{version}",
    tag = "Source",
    object_hash | default = "6d47c2b56790451c118a7a5d6a905c7a0f0ca51ba7adeaf5321f576d95ed385a",
    origin = {
      tag = "Http",
      url = "https://github.com/libjpeg-turbo/libjpeg-turbo/releases/download/%{version}/libjpeg-turbo-%{version}.tar.gz",
    },
  }
  in

  let libjpeg_turbo = {
    name = "libjpeg-turbo-%{inputs.source.version}",
    tag = "Cmake",
    deps = {
      build = [],
      runtime = [
        pkgs.c_runtime,
      ],
    },
    config = {
      cmake_args = [
        "-DCMAKE_INSTALL_LIBDIR=lib",
        "-DCMAKE_SKIP_INSTALL_RPATH=ON",
        "-DENABLE_STATIC=0",
        "-DWITH_SIMD=0",
      ],
    },
    inputs = {
      source = pkgs.libjpeg_turbo_src,
    },
  }
  in

  {
    include [
      libjpeg_turbo_src,
      libjpeg_turbo,
    ],
  }
