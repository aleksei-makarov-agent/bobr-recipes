# AGENTS: Glycin launches its image loaders via bwrap outside Flatpak.
# Use unprivileged user namespaces, not a setuid helper.
fun pkgs =>
  let bubblewrap_src = {
    nvchecker = {
      source = "git",
      git = "https://github.com/containers/bubblewrap.git",
      include_regex = "v\\d+(?:\\.\\d+)+",
      prefix = "v",
    },
    version | default = "0.13.1",
    name = "bubblewrap-src-%{version}",
    tag = "Source",
    object_hash | default = "0e85c8702248b8dd64144f594147553650cdd0e4c951690345faace79c217c4d",
    origin = {
      tag = "Http",
      url = "https://github.com/containers/bubblewrap/releases/download/v%{version}/bubblewrap-%{version}.tar.xz",
    },
  }
  in

  let bubblewrap = {
    name = "bubblewrap-%{inputs.source.version}",
    tag = "Meson",
    deps = {
      build = [
        pkgs.libcap,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.libcap_libs,
      ],
    },
    config = {
      setup_args = [
        "--buildtype=release",
        "-Dtests=false",
        "-Dman=disabled",
        "-Dbash_completion=disabled",
        "-Dzsh_completion=disabled",
      ],
    },
    inputs = {
      source = pkgs.bubblewrap_src,
    },
  }
  in

  {
    include [
      bubblewrap_src,
      bubblewrap,
    ],
  }
