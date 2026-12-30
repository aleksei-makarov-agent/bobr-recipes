fun pkgs =>
  let libffi_src = {
    nvchecker = {
      source = "git",
      git = "https://github.com/libffi/libffi.git",
      include_regex = "v\\d+(?:\\.\\d+)+",
      prefix = "v",
    },
    version | default = "3.8.3",
    name = "libffi-src-%{version}",
    tag = "Source",
    object_hash | default = "ec4eced49619165c5a18a66b00a0a501250e74eb1b0e7b6547c8beabf95a98e2",
    origin = {
      tag = "Http",
      url = "https://github.com/libffi/libffi/releases/download/v%{version}/libffi-%{version}.tar.gz",
    },
  }
  in

  let libffi = {
    name = "libffi-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [],
      runtime = [
        pkgs.c_runtime,
      ],
    },
    config = {
      configure_args = [
        "--disable-static",
        # --with-gcc-arch=native passes -march=native, tuning to the build
        # host CPU: non-reproducible across machines and non-portable (older
        # target CPUs would SIGILL). Build a generic baseline library instead.
        "--without-gcc-arch",
      ],
    },
    inputs = {
      source = pkgs.libffi_src,
    },
  }
  in

  {
    include [
      libffi_src,
      libffi,
    ],
  }
