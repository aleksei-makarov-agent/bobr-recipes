fun pkgs =>
  let groff_src = {
    nvchecker = {
      source = "git",
      git = "https://git.savannah.gnu.org/git/groff.git",
      include_regex = "\\d+(?:\\.\\d+)+",
    },
    version | default = "1.25.0",
    name = "groff-src-%{version}",
    tag = "Source",
    object_hash | default = "24d103a07eb79e418963bce206c8771b649871f83bda2fd4c2e65529c1c56921",
    origin = {
      tag = "Http",
      url = [
        "https://ftp.gnu.org/gnu/groff/groff-%{version}.tar.gz",
        "https://mirrors.kernel.org/gnu/groff/groff-%{version}.tar.gz",
      ],
    },
  }
  in

  let groff = {
    name = "groff-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [],
      runtime = [
        pkgs.c_runtime,
        pkgs.gcc,
        pkgs.perl,
      ],
    },
    config = {
      env = {
        PAGE = "A4",
      },
    },
    inputs = {
      source = pkgs.groff_src,
    },
  }
  in

  {
    include [
      groff_src,
      groff,
    ],
  }
