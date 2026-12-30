let recipe = import "../recipe-lib.ncl" in

fun pkgs =>
  let coreutils_src = {
    nvchecker = {
      source = "git",
      git = "https://git.savannah.gnu.org/git/coreutils.git",
      include_regex = "v\\d+(?:\\.\\d+)+",
      prefix = "v",
    },
    version | default = "9.13",
    name = "coreutils-src-%{version}",
    tag = "Source",
    object_hash | default = "10eecd69e248a3c78c8103acbedb28eaa40e8d411f0f2bc779ba1c016daa78f9",
    origin = {
      tag = "Http",
      url = [
        "https://ftp.gnu.org/gnu/coreutils/coreutils-%{version}.tar.xz",
        "https://mirrors.kernel.org/gnu/coreutils/coreutils-%{version}.tar.xz",
      ],
    },
  }
  in

  let coreutils_gen1 = {
    name = "coreutils-gen1-%{inputs.source.version}",
    tag = "AutotoolsStageRootfs",
    config = {
      configure_args = [
        "--disable-nls",
        "--without-selinux",
        "--without-openssl",
        "--without-libgmp",
        "--enable-no-install-program=hostname,kill,uptime",
      ],
      post_install = {
        name = "fixup_chroot_install",
        run_as = "root",
        argv = [
          "/bin/sh",
          "-ec",
          m%"
            mkdir -pv "/stage/usr/share/man/man8"
            mv -v "/stage/usr/share/man/man1/chroot.1" \
                  "/stage/usr/share/man/man8/chroot.8"
            sed -i 's/"1"/"8"/' \
                   "/stage/usr/share/man/man8/chroot.8"
          "%,
        ],
      },
    },
    inputs = {
      _rootfs = pkgs.oci_buildpack_deps_rootfs,
      source = pkgs.coreutils_src,
    },
  }
  in

  let coreutils = {
    name = "coreutils-%{inputs.source.version}",
    tag = "AutotoolsStageRootfs",
    config = {
      configure_args = [
        "--disable-nls",
        "--without-selinux",
        "--without-openssl",
        "--without-libgmp",
        "--enable-no-install-program=hostname,kill,uptime",
      ],
      post_install = {
        name = "fixup_chroot_install",
        run_as = "root",
        argv = [
          "/bin/sh",
          "-ec",
          m%"
            mkdir -pv "/stage/usr/share/man/man8"
            mv -v "/stage/usr/share/man/man1/chroot.1" \
                  "/stage/usr/share/man/man8/chroot.8"
            sed -i 's/"1"/"8"/' \
                   "/stage/usr/share/man/man8/chroot.8"
          "%,
        ],
      },
    },
    inputs = {
      _rootfs = recipe.bootstrap_toolchain_rootfs pkgs "coreutils-build-rootfs" [],
      source = pkgs.coreutils_src,
    },
  }
  in

  {
    include [
      coreutils_src,
      coreutils_gen1,
      coreutils,
    ],
  }
