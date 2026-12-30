fun pkgs =>
  let weston_src = {
    nvchecker = {
      source = "git",
      git = "https://gitlab.freedesktop.org/wayland/weston.git",
      include_regex = "\\d+\\.(?!9\\d\\.)\\d+\\.(?!9\\d)\\d+",
    },
    version | default = "16.0.2",
    name = "weston-src-%{version}",
    tag = "Source",
    object_hash | default = "49dd87d18cb229384264d2f69cb5a51f14f61a111e9227bfedb91b3ca8c39643",
    origin = {
      tag = "Http",
      url = "https://gitlab.freedesktop.org/wayland/weston/-/releases/%{version}/downloads/weston-%{version}.tar.xz",
    },
  }
  in

  # Reference Wayland compositor, used to validate the graphical session path
  # (step 3). DRM backend + GL renderer (Mesa/virgl), desktop-shell + demo
  # clients (weston-terminal). Seat management via libseat/seatd (not
  # systemd/logind yet). No X/Xwayland, no RDP/VNC/pipewire/remoting.
  let weston = {
    name = "weston-%{inputs.source.version}",
    tag = "Meson",
    deps = {
      build = [
        pkgs.wayland,
        pkgs.wayland_protocols,
        pkgs.libxkbcommon,
        pkgs.libinput,
        pkgs.pixman,
        pkgs.seatd,
        pkgs.cairo,
        pkgs.libdrm,
        pkgs.mesa_guest,
        pkgs.freetype,
        pkgs.fontconfig,
        pkgs.libpng,
        pkgs.libdisplay_info,
        pkgs.systemd_dev,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.wayland,
        pkgs.libxkbcommon,
        pkgs.libinput,
        pkgs.pixman,
        pkgs.seatd,
        pkgs.cairo,
        pkgs.libdrm_libs,
        pkgs.mesa_guest,
        pkgs.libpng,
        pkgs.libdisplay_info,
        pkgs.systemd_libs,
      ],
    },
    config = {
      setup_args = [
        "--buildtype=release",
        "--libdir=/usr/lib",
        "--wrap-mode=nodownload",
        "-Dbackend-drm=true",
        "-Dbackend-default=drm",
        "-Dbackend-headless=false",
        "-Dbackend-wayland=false",
        "-Dbackend-x11=false",
        "-Dbackend-pipewire=false",
        "-Dbackend-rdp=false",
        "-Dbackend-vnc=false",
        "-Drenderer-gl=true",
        # Vulkan renderer deferred (see TODO_vulkan_guest.md); we render via GL
        # (virgl). Without this, weston requires a vulkan SDK it can't find.
        "-Drenderer-vulkan=false",
        "-Dxwayland=false",
        "-Dshell-desktop=true",
        "-Dshell-ivi=false",
        "-Dshell-kiosk=false",
        # Lua shell defaults on and needs Lua >= 5.4 (not packaged); we use
        # desktop-shell.
        "-Dshell-lua=false",
        # Demo clients (weston-editor/image/flower/dnd/...) use the toytoolkit
        # and weston-editor hard-requires pangocairo; off to avoid the
        # pango/glib chain for now. Note weston-terminal is NOT here -- it is a
        # -Dtools entry (default on) and stays built; likewise -Dsimple-clients.
        "-Ddemo-clients=false",
        "-Dcolor-management-lcms=false",
        "-Dimage-jpeg=false",
        "-Dimage-webp=false",
        # The deprecated remoting and PipeWire plugins default to off.
        # libseat is the launcher (auto-detected via pkg-config;
        # provided by seatd). systemd/logind integration off -- we use seatd.
        "-Dsystemd=false",
        "-Ddoc=false",
      ],
    },
    inputs = {
      source = pkgs.weston_src,
    },
  }
  in

  {
    include [
      weston_src,
      weston,
    ],
  }
