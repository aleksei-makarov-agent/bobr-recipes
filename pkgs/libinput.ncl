fun pkgs =>
  let libinput_src = {
    nvchecker = {
      source = "git",
      git = "https://gitlab.freedesktop.org/libinput/libinput.git",
      include_regex = "\\d+(?:\\.\\d+)+",
      exclude_regex = ".*\\.9\\d\\d",
    },
    version | default = "1.33.1",
    name = "libinput-src-%{version}",
    tag = "Source",
    object_hash | default = "53639c9cfb7b7d8f61fa9e8e15b741eae8d224e3b819d7aa9ebfd6efda1fec98",
    origin = {
      tag = "Http",
      url = "https://gitlab.freedesktop.org/libinput/libinput/-/archive/%{version}/libinput-%{version}.tar.gz",
    },
  }
  in

  # Input handling for the compositor. Needs libevdev and libudev (from
  # systemd). libwacom/debug-gui/tests/docs off to keep the dep set minimal.
  let libinput = {
    name = "libinput-%{inputs.source.version}",
    tag = "Meson",
    deps = {
      build = [
        pkgs.libevdev,
        pkgs.mtdev,
        pkgs.systemd_dev,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.libevdev,
        pkgs.mtdev,
        pkgs.systemd_libs,
      ],
    },
    config = {
      setup_args = [
        "--buildtype=release",
        "--libdir=/usr/lib",
        "-Dlibwacom=false",
        "-Ddebug-gui=false",
        "-Dtests=false",
        "-Ddocumentation=false",
      ],
    },
    inputs = {
      source = pkgs.libinput_src,
    },
  }
  in

  {
    include [
      libinput_src,
      libinput,
    ],
  }
