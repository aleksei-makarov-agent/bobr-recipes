fun pkgs =>
  # Configure version and hash through pkgs.gettext_src.
  let gettext_src = {
    nvchecker = {
      source = "git",
      git = "https://git.savannah.gnu.org/git/gettext.git",
      include_regex = "v\\d+(?:\\.\\d+)+",
      prefix = "v",
    },
    version | default = "1.0",
    name = "gettext-src-%{version}",
    tag = "Source",
    object_hash | default = "71132a3fb71e68245b8f2ac4e9e97137d3e5c02f415636eb508ae607bc01add7",
    origin = {
      tag = "Http",
      url = [
        "https://ftp.gnu.org/gnu/gettext/gettext-%{version}.tar.xz",
        "https://mirrors.kernel.org/gnu/gettext/gettext-%{version}.tar.xz",
      ],
    },
  }
  in

  let gettext = {
    name = "gettext-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [],
      runtime = [
        pkgs.c_runtime,
        pkgs.gcc_libstdcxx,
        pkgs.gcc_libgomp,
      ],
    },
    config = {
      configure_args = [
        "--disable-static",
        "--docdir=/usr/share/doc/gettext-%{inputs.source.version}",
      ],
      post_install = {
        name = "fix_preloadable_libintl_permissions",
        run_as = "root",
        argv = [
          "chmod",
          "-v",
          "0755",
          "/usr/lib/preloadable_libintl.so",
        ],
      },
    },
    inputs = {
      source = pkgs.gettext_src,
    },
  }
  in

  {
    include [
      gettext,
      gettext_src,
    ],
  }
