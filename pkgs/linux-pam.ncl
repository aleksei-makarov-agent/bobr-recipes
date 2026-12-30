let recipe = import "../recipe-lib.ncl" in

fun pkgs =>
  let linux_pam_src = {
    nvchecker = {
      source = "git",
      git = "https://github.com/linux-pam/linux-pam.git",
      include_regex = "v\\d+(?:\\.\\d+)+",
      prefix = "v",
    },
    version | default = "1.7.4",
    name = "linux-pam-src-%{version}",
    tag = "Source",
    object_hash | default = "c343f85891c6fbdd039599612a63144a4c6ebc1b74cad7cfd1e49315d67c0ab2",
    origin = {
      tag = "Http",
      url = "https://github.com/linux-pam/linux-pam/releases/download/v%{version}/Linux-PAM-%{version}.tar.xz",
    },
  }
  in

  # Linux-PAM: libpam + the base modules (pam_unix, pam_permit, pam_env,
  # pam_loginuid, ...) needed for a login session. This is the prerequisite for
  # systemd's pam_systemd.so (built separately once systemd is rebuilt with
  # -Dpam=enabled): pam_systemd registers the logind session at login. Modules
  # install to $libdir/security (= /usr/lib/security). pam_unix links libcrypt
  # (libxcrypt) to verify /etc/shadow. Docs/NLS/selinux/audit/nis/db/econf are
  # off to avoid xsltproc/gettext/libselinux/libaudit/libdb/libeconf deps we do
  # not carry. flex/bison are for the legacy pam_conv1 config converter.
  let linux_pam = {
    name = "linux-pam-%{inputs.source.version}",
    tag = "Meson",
    deps = {
      build = [
        pkgs.libxcrypt,
        pkgs.flex,
        pkgs.bison,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.libxcrypt_libs,
      ],
    },
    config = {
      setup_args = [
        "--sysconfdir=/etc",
        "--sbindir=bin",
        "--libdir=lib",
        "-Dvendordir=",
        "-Di18n=disabled",
        "-Ddocs=disabled",
        "-Dselinux=disabled",
        "-Daudit=disabled",
        "-Dnis=disabled",
        "-Dpam_userdb=disabled",
        "-Deconf=disabled",
        "-Dexamples=false",
        "-Dpam_unix=enabled",
      ],
      # Keep /etc/security in sysconfdir, but leave /etc/environment to
      # the base filesystem. pam_env/meson.build links to the shared file.
      pre_configure = {
        name = "drop_pam_env_environment_install",
        run_as = "build-user",
        argv = [
          "sed",
          "-zi",
          "s/  install_data(\\n    'environment',[^)]*)\\n//",
          "modules/module-meson.build",
        ],
      },
    },
    inputs = {
      source = pkgs.linux_pam_src,
    },
  }
  in

  # libpam.so alone, for downstream runtime closures (systemd's pam_systemd.so
  # links libpam.so.0). The PAM modules themselves (pam_unix, pam_systemd, ...)
  # live under /usr/lib/security and come from the full `linux_pam` package that
  # the rootfs merges in.
  let linux_pam_libs =
    recipe.split.libs pkgs.linux_pam "usr/lib/libpam*.so*"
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
      linux_pam_src,
      linux_pam,
      linux_pam_libs,
    ],
  }
