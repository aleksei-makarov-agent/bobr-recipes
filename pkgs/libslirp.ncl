fun pkgs =>
  # Configure version and hash through pkgs.libslirp_src.
  let libslirp_src = {
    nvchecker = {
      source = "git",
      git = "https://gitlab.freedesktop.org/slirp/libslirp.git",
      include_regex = "v\\d+(?:\\.\\d+)+",
      prefix = "v",
    },
    version | default = "4.9.9",
    name = "libslirp-src-%{version}",
    tag = "Source",
    object_hash | default = "687025a9920bbb2ac22359b7fba0a29f445d2707d40e3177b1c4609f5cadf2e3",
    origin = {
      tag = "Http",
      url = "https://gitlab.freedesktop.org/slirp/libslirp/-/archive/v%{version}/libslirp-v%{version}.tar.gz",
    },
  }
  in

  let libslirp = {
    name = "libslirp-%{inputs.source.version}",
    tag = "Meson",
    deps = {
      build = [
        pkgs.glib,
        pkgs.pkgconf,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.glib,
      ],
    },
    config = {
      pre_configure = {
        name = "record_tarball_version",
        run_as = "build-user",
        argv = [
          "/bin/sh",
          "-ec",
          "printf '%s\\n' '%{inputs.source.version}' > .tarball-version",
        ],
      },
      setup_args = [
        "--buildtype=release",
        "--libdir=/usr/lib",
      ],
      post_install = {
        name = "check_install",
        run_as = "root",
        argv = [
          "/bin/sh",
          "-ec",
          "test -s /usr/lib/libslirp.so.0 && test -s /usr/lib/pkgconfig/slirp.pc",
        ],
      },
    },
    inputs = {
      source = pkgs.libslirp_src,
    },
  }
  in

  {
    include [libslirp, libslirp_src],
  }
