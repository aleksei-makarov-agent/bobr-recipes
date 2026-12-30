let recipe = import "../recipe-lib.ncl" in

fun pkgs =>
  # Configure version and hash through pkgs.acl_src.
  let acl_src = {
    nvchecker = {
      source = "git",
      git = "https://git.savannah.gnu.org/git/acl.git",
      include_regex = "v\\d+(?:\\.\\d+)+",
      prefix = "v",
    },
    version | default = "2.4.0",
    name = "acl-src-%{version}",
    tag = "Source",
    object_hash | default = "e661131456d2708a01c614a0f400e11d7d1bfaeb6f3e74b75bb980b72f0161a3",
    origin = {
      tag = "Http",
      url = [
        "https://download.savannah.gnu.org/releases/acl/acl-%{version}.tar.xz",
        "https://deb.debian.org/debian/pool/main/a/acl/acl_%{version}.orig.tar.xz",
      ],
    },
  }
  in

  let acl = {
    name = "acl-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [
        pkgs.attr,
      ],
      runtime = [
        pkgs.c_runtime,
      ],
    },
    config = {
      configure_args = [
        "--disable-static",
        "--docdir=/usr/share/doc/acl-%{inputs.source.version}",
      ],
    },
    inputs = {
      source = pkgs.acl_src,
    },
  }
  in

  let acl_libs =
    recipe.split.libs pkgs.acl "usr/lib/*.so*"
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
      acl,
      acl_libs,
      acl_src,
    ],
  }
