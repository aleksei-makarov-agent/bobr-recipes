fun pkgs =>
  let texinfo_src = {
    nvchecker = {
      source = "git",
      git = "https://git.savannah.gnu.org/git/texinfo.git",
      include_regex = "texinfo-\\d+(?:\\.\\d+)+",
      prefix = "texinfo-",
    },
    version | default = "7.3",
    name = "texinfo-src-%{version}",
    tag = "Source",
    object_hash | default = "51f74eb0f51cfa9873b85264dfdd5d46e8957ec95b88f0fb762f63d9e164c72e",
    origin = {
      tag = "Http",
      url = [
        "https://ftp.gnu.org/gnu/texinfo/texinfo-%{version}.tar.xz",
        "https://mirrors.kernel.org/gnu/texinfo/texinfo-%{version}.tar.xz",
      ],
    },
  }
  in

  let texinfo = {
    name = "texinfo-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [
        pkgs.ncurses,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.ncurses_libs,
        pkgs.perl,
      ],
    },
    config = {
      post_install = [
        {
          name = "install_tex_support",
          run_as = "root",
          cwd = "@{build}/build",
          argv = [
            "/bin/sh",
            "-ec",
            "make TEXMF=/usr/share/texmf install-tex",
          ],
        },
        # Without DESTDIR the `make install` step runs install-info, which
        # creates the system-wide /usr/share/info/dir TOC. Packages must not
        # ship that derived index (each would clobber the others on merge);
        # drop the copy we just created -- it is an upper-only file, so the
        # layer stays additive.
        {
          name = "drop_info_dir",
          run_as = "root",
          argv = ["rm", "-fv", "/usr/share/info/dir"],
        },
      ],
    },
    inputs = {
      source = pkgs.texinfo_src,
    },
  }
  in

  {
    include [
      texinfo_src,
      texinfo,
    ],
  }
