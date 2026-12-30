fun pkgs =>
  # Configure version and hash through pkgs.procps_ng_src.
  let procps_ng_src = {
    nvchecker = {
      source = "git",
      git = "https://gitlab.com/procps-ng/procps.git",
      include_regex = "v\\d+(?:\\.\\d+)+",
      prefix = "v",
    },
    version | default = "4.0.8",
    name = "procps-ng-src-%{version}",
    tag = "Source",
    object_hash | default = "a809a371a568a35d7d827ab585061e0cea344b2967c3af864cfd3d3ba3c2d0b3",
    origin = {
      tag = "Http",
      url = [
        "https://downloads.sourceforge.net/project/procps-ng/Production/procps-ng-%{version}.tar.xz",
        "https://sourceforge.net/projects/procps-ng/files/Production/procps-ng-%{version}.tar.xz/download",
      ],
    },
  }
  in

  let procps_ng = {
    name = "procps-ng-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [
        pkgs.pkgconf,
        pkgs.ncurses,
        pkgs.systemd,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.ncurses_libs,
        pkgs.systemd_libs,
      ],
    },
    config = {
      configure_args = [
        "--docdir=/usr/share/doc/procps-ng-%{inputs.source.version}",
        "--sbindir=/usr/bin",
        "--disable-static",
        "--disable-kill",
        "--enable-watch8bit",
        "--with-systemd",
      ],
    },
    inputs = {
      source = pkgs.procps_ng_src,
    },
  }
  in

  {
    include [
      procps_ng,
      procps_ng_src,
    ],
  }
