fun pkgs =>
  let xkeyboard_config_src = {
    # AGENTS: Check GitLab releases; the X.org archive can lag behind.
    nvchecker = {
      source = "git",
      git = "https://gitlab.freedesktop.org/xkeyboard-config/xkeyboard-config.git",
      include_regex = "xkeyboard-config-\\d+(?:\\.\\d+)+",
      prefix = "xkeyboard-config-",
    },
    version | default = "2.48",
    name = "xkeyboard-config-src-%{version}",
    tag = "Source",
    object_hash | default = "b77041324f0109f77161ee43743fe04baa485866af8460d31e476ad3f7648fd5",
    origin = {
      tag = "Http",
      url = [
        "https://www.x.org/releases/individual/data/xkeyboard-config/xkeyboard-config-%{version}.tar.xz",
        "https://downloads.yoctoproject.org/mirror/sources/xkeyboard-config-%{version}.tar.xz",
      ],
    },
  }
  in

  # Keymap data consumed by libxkbcommon at runtime (installed under
  # /usr/share/X11/xkb). Data only -- no runtime libraries.
  let xkeyboard_config = {
    name = "xkeyboard-config-%{inputs.source.version}",
    tag = "Meson",
    deps = {
      build = [
        pkgs.gettext,
        # The rules/*.part files are generated with m4 (perl for a few helpers).
        pkgs.m4,
        pkgs.perl,
      ],
      runtime = [],
    },
    config = {
      setup_args = [
        "--buildtype=release",
        "-Dxorg-rules-symlinks=true",
      ],
    },
    inputs = {
      source = pkgs.xkeyboard_config_src,
    },
  }
  in

  {
    include [
      xkeyboard_config_src,
      xkeyboard_config,
    ],
  }
