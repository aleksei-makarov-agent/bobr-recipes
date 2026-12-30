fun pkgs =>
  let inetutils_src = {
    nvchecker = {
      source = "regex",
      url = "https://ftp.gnu.org/gnu/inetutils/",
      regex = "(?<![\\w.-])inetutils-(\\d+(?:\\.\\d+)+)\\.tar\\.(?:gz|bz2|xz)",
    },
    version | default = "2.8",
    name = "inetutils-src-%{version}",
    tag = "Source",
    object_hash | default = "57b3cf4f77555992881e5ba2a09a63b05aa2c56342a60ed4305b5f45938390b5",
    origin = {
      tag = "Http",
      url = [
        "https://ftp.gnu.org/gnu/inetutils/inetutils-%{version}.tar.gz",
        "https://mirrors.kernel.org/gnu/inetutils/inetutils-%{version}.tar.gz",
      ],
    },
  }
  in

  let inetutils = {
    name = "inetutils-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [
        pkgs.ncurses,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.ncurses_libs,
      ],
    },
    config = {
      pre_configure = {
        name = "patch_telnet",
        run_as = "build-user",
        argv = [
          "/bin/sh",
          "-ec",
          "sed -i 's/def HAVE_TERMCAP_TGETENT/ 1/' telnet/telnet.c",
        ],
      },
      # telnet uses both curses (cbreak, in libncursesw) and termcap (tgetent,
      # now split into libtinfo by our ncurses --with-termlib build). Its
      # configure only picks up the termcap library, so force both onto the link
      # line; --as-needed drops the unused ones from the non-telnet tools.
      env = { LIBS = "-lncursesw -ltinfo" },
      configure_args = [
        "--bindir=/usr/bin",
        "--localstatedir=/var",
        "--disable-logger",
        "--disable-whois",
        "--disable-rcp",
        "--disable-rexec",
        "--disable-rlogin",
        "--disable-rsh",
        "--disable-servers",
      ],
    },
    inputs = {
      source = pkgs.inetutils_src,
    },
  }
  in

  {
    include [
      inetutils_src,
      inetutils,
    ],
  }
