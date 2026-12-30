fun pkgs =>
  let grub_src = {
    nvchecker = {
      source = "regex",
      url = "https://ftp.gnu.org/gnu/grub/",
      regex = "(?<![\\w.-])grub-(\\d+(?:\\.\\d+)+)\\.tar\\.(?:gz|bz2|xz)",
    },
    version | default = "2.14",
    name = "grub-src-%{version}",
    tag = "Source",
    object_hash | default = "bc8d3c73535b8838d8c8e2654d73edc4e6ae8c8acdb45d5df5dc9a1547446d43",
    origin = {
      tag = "Http",
      url = [
        "https://ftp.gnu.org/gnu/grub/grub-%{version}.tar.xz",
        "https://mirrors.kernel.org/gnu/grub/grub-%{version}.tar.xz",
      ],
    },
  }
  in

  # AGENTS: Revert the autoconf-archive check and --image-base probe
  # together. GNU ld 2.47 accepts --image-base but shifts i386-pc .text
  # past 0x9000; GRUB needs -Ttext instead.
  let revert_autoconf_archive = {
    name = "grub-revert-autoconf-archive-patch",
    tag = "Source",
    object_hash = "908943dd4738f23655e017ffc99ed68c5659ec20820d2bdec6b44fc0deb8b799",
    origin = {
      tag = "Http",
      url = "https://github.com/rhboot/grub2/commit/7b72d6cbd548f714a0122c3cd1dd9a70db10894a.patch",
    },
  }
  in

  let revert_image_base = {
    name = "grub-revert-image-base-patch",
    tag = "Source",
    object_hash = "e26c58a6d212d4369b29bfa8b96b690ff834cd2662b333e05c8131b2e5214c7c",
    origin = {
      tag = "Http",
      url = "https://github.com/rhboot/grub2/commit/1dc2986c7e8480d955f87d276d31400116a21fac.patch",
    },
  }
  in

  let grub = {
    name = "grub-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [
        pkgs.bison,
        pkgs.flex,
        pkgs.python,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.xz_libs,
      ],
    },
    config = {
      pre_configure = {
        name = "regenerate_configure",
        run_as = "build-user",
        # Keep make from rerunning aclocal-1.16: the shipped aclocal.m4
        # already includes acinclude.m4 and only configure needs rebuilding.
        argv = [
          "/bin/sh",
          "-ec",
          "touch -r aclocal.m4 acinclude.m4 configure.ac; autoconf -f",
        ],
      },
      configure_args = [
        "--sysconfdir=/etc",
        "--sbindir=/usr/bin",
        "--disable-efiemu",
        "--disable-werror",
      ],
      post_install = {
        name = "move_grub_bash_completion",
        run_as = "root",
        argv = [
          "/bin/sh",
          "-ec",
          m%"
            install -vdm755 "/usr/share/bash-completion/completions"
            if [ -f "/etc/bash_completion.d/grub" ]; then
              mv -v "/etc/bash_completion.d/grub" \
                    "/usr/share/bash-completion/completions/grub"
              rmdir -p --ignore-fail-on-non-empty "/etc/bash_completion.d" 2>/dev/null || true
            fi
          "%,
        ],
      },
    },
    inputs = {
      source = pkgs.grub_src,
      patch_1 = revert_autoconf_archive,
      patch_2 = revert_image_base,
    },
  }
  in

  {
    include [
      grub_src,
      grub,
    ],
  }
