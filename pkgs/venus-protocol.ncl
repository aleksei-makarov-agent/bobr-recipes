fun pkgs =>
  # AGENTS: Match Mesa's exact venus-protocol dependency for virtio Vulkan.
  # Install the headers ahead of time to avoid Meson's Git fallback.
  let venus_protocol_src = {
    version | default = "1.1.3",
    name = "venus-protocol-src-%{version}",
    tag = "Source",
    object_hash | default = "c5a362ca28e0a35042db1baeadaf9183500b216841e49d72714b80bae50b4445",
    origin = {
      tag = "Http",
      url = "https://gitlab.freedesktop.org/virgl/venus-protocol/-/archive/v%{version}/venus-protocol-v%{version}.tar.gz",
    },
  }
  in

  let venus_protocol = {
    name = "venus-protocol-%{inputs.source.version}",
    tag = "Meson",
    deps = {
      build = [pkgs.python_mako],
      runtime = [],
    },
    config = {
      setup_args = ["--buildtype=release"],
    },
    inputs = {
      source = pkgs.venus_protocol_src,
    },
  }
  in

  {
    include [
      venus_protocol_src,
      venus_protocol,
    ],
  }
