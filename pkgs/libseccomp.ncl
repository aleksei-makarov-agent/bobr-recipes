# libseccomp -- syscall-filtering library, required by glycin's libglycin (it
# sandboxes image loaders with seccomp). Plain C autotools library. The release
# tarball ships the pre-generated gperf syscall table (`syscalls.perf.c`), but
# `gperf` is kept as a build dep since configure probes for it.
# Configure version and hash through `pkgs.libseccomp_src`.
fun pkgs =>
  let libseccomp_src = {
    nvchecker = {
      source = "git",
      git = "https://github.com/seccomp/libseccomp.git",
      include_regex = "v\\d+(?:\\.\\d+)+",
      prefix = "v",
    },
    version | default = "2.6.2",
    name = "libseccomp-src-%{version}",
    tag = "Source",
    object_hash | default = "6b845d352c6d7887d8d134c43d86850d40f5dcee11ad1675c18197ae4d869d42",
    origin = {
      tag = "Http",
      url = "https://github.com/seccomp/libseccomp/releases/download/v%{version}/libseccomp-%{version}.tar.gz",
    },
  }
  in

  let libseccomp = {
    name = "libseccomp-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [
        pkgs.gperf,
      ],
      runtime = [
        pkgs.c_runtime,
      ],
    },
    config = {
      configure_args = [
        "--disable-static",
      ],
    },
    inputs = {
      source = pkgs.libseccomp_src,
    },
  }
  in

  {
    include [
      libseccomp_src,
      libseccomp,
    ],
  }
