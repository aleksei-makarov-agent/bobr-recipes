let recipe = import "../recipe-lib.ncl" in

fun pkgs =>
  # Configure version and hash through pkgs.attr_src.
  let attr_src = {
    nvchecker = {
      source = "git",
      git = "https://git.savannah.gnu.org/git/attr.git",
      include_regex = "v\\d+(?:\\.\\d+)+",
      prefix = "v",
    },
    version | default = "2.6.0",
    name = "attr-src-%{version}",
    tag = "Source",
    object_hash | default = "6c8a2148a7b85043b68492bce43316b0e2e214fc4e628c7ede078e76e216330b",
    origin = {
      tag = "Http",
      url = [
        "https://download.savannah.gnu.org/releases/attr/attr-%{version}.tar.xz",
        "https://deb.debian.org/debian/pool/main/a/attr/attr_%{version}.orig.tar.xz",
      ],
    },
  }
  in

  let attr = {
    name = "attr-%{inputs.source.version}",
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
        "--sysconfdir=/etc",
        "--docdir=/usr/share/doc/attr-%{inputs.source.version}",
      ],
    },
    inputs = {
      source = pkgs.attr_src,
    },
  }
  in

  let attr_libs =
    recipe.split.libs pkgs.attr "usr/lib/*.so*"
    & {
      deps = {
        build = [],
        runtime = [
          pkgs.c_runtime,
        ],
      },
    }
  in

  {
    include [
      attr,
      attr_libs,
      attr_src,
    ],
  }
