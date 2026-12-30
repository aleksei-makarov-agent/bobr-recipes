fun pkgs =>
  # Configure version and hash through pkgs.iproute2_src.
  let iproute2_src = {
    nvchecker = {
      source = "git",
      git = "https://git.kernel.org/pub/scm/network/iproute2/iproute2.git",
      include_regex = "v\\d+(?:\\.\\d+)+",
      prefix = "v",
    },
    version | default = "7.4.0",
    name = "iproute2-src-%{version}",
    tag = "Source",
    object_hash | default = "4aeec92e1997e8a01ed67dd3677f243dd8c4342f972e82e7cd57dfdad92ec250",
    origin = {
      tag = "Http",
      url = "https://www.kernel.org/pub/linux/utils/net/iproute2/iproute2-%{version}.tar.xz",
    },
  }
  in

  let iproute2 = {
    name = "iproute2-%{inputs.source.version}",
    tag = "Makefile",
    deps = {
      build = [
        pkgs.bison,
        pkgs.flex,
        pkgs.pkgconf,
      ],
      runtime = [
        pkgs.c_runtime,
      ],
    },
    config = {
      pre_build = {
        name = "prepare_iproute2_sources",
        run_as = "build-user",
        argv = [
          "/bin/sh",
          "-ec",
          m%"
            sed -i /ARPD/d Makefile
            rm -fv man/man8/arpd.8
          "%,
        ],
      },
      make_args = [
        "NETNS_RUN_DIR=/run/netns",
        "SBINDIR=/usr/bin",
      ],
      post_install = {
        name = "install_docs",
        run_as = "root",
        cwd = "@{build}/source",
        argv = [
          "/bin/sh",
          "-ec",
          "install -vDm644 COPYING README* -t \"/usr/share/doc/iproute2-%{inputs.source.version}\"",
        ],
      },
    },
    inputs = {
      source = pkgs.iproute2_src,
    },
  }
  in

  {
    include [
      iproute2,
      iproute2_src,
    ],
  }
