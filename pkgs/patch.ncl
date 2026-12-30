let recipe = import "../recipe-lib.ncl" in

fun pkgs =>
  let patch_src = {
    nvchecker = {
      source = "git",
      git = "https://git.savannah.gnu.org/git/patch.git",
      include_regex = "v\\d+(?:\\.\\d+)+",
      prefix = "v",
    },
    version | default = "2.8.1",
    name = "patch-src-%{version}",
    tag = "Source",
    object_hash | default = "3240c7959c5347c8ed347e3c4201c0337bf4240d5cf09d68889e58eeaba30e17",
    origin = {
      tag = "Http",
      url = [
        "https://ftp.gnu.org/gnu/patch/patch-%{version}.tar.xz",
        "https://mirrors.kernel.org/gnu/patch/patch-%{version}.tar.xz",
      ],
    },
  }
  in

  let patch_gen1 = {
    name = "patch-gen1-%{inputs.source.version}",
    tag = "AutotoolsStageRootfs",
    config = {
      configure_args = ["--disable-nls"],
    },
    inputs = {
      _rootfs = pkgs.oci_buildpack_deps_rootfs,
      source = pkgs.patch_src,
    },
  }
  in

  let patch = {
    name = "patch-%{inputs.source.version}",
    tag = "AutotoolsStageRootfs",
    config = {
      configure_args = ["--disable-nls"],
    },
    inputs = {
      _rootfs = recipe.bootstrap_toolchain_rootfs pkgs "patch-build-rootfs" [],
      source = pkgs.patch_src,
    },
  }
  in

  {
    include [
      patch_src,
      patch_gen1,
      patch,
    ],
  }
