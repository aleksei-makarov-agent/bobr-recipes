# libgcrypt -- the GnuPG general-purpose crypto library. gcr (linked by
# gnome-shell) needs it. Plain Autotools; finds libgpg-error via its
# gpg-error-config in the build rootfs. Ships libgcrypt-config (meson consumers
# such as gcr locate it through that config tool, so no .pc is required).
# Configure version and hash through `pkgs.libgcrypt_src`.
fun pkgs =>
  let libgcrypt_src = {
    nvchecker = {
      source = "regex",
      url = "https://gnupg.org/ftp/gcrypt/libgcrypt/",
      regex = "(?<![\\w.-])libgcrypt-(\\d+(?:\\.\\d+)+)\\.tar\\.(?:gz|bz2|xz)",
    },
    version | default = "1.12.5",
    name = "libgcrypt-src-%{version}",
    tag = "Source",
    object_hash | default = "e44f3071bd66b6b06b7982af42bef28001984f7ea240f9fa74b575202686cbdd",
    origin = {
      tag = "Http",
      url = "https://gnupg.org/ftp/gcrypt/libgcrypt/libgcrypt-%{version}.tar.bz2",
    },
  }
  in

  let libgcrypt = {
    name = "libgcrypt-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [
        pkgs.libgpg_error,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.libgpg_error,
      ],
    },
    config = {
      configure_args = [
        "--disable-static",
        "--disable-doc",
      ],
    },
    inputs = {
      source = pkgs.libgcrypt_src,
    },
  }
  in

  {
    include [
      libgcrypt_src,
      libgcrypt,
    ],
  }
