fun pkgs =>
  let vulkan_headers_src = {
    # AGENTS: Check the same vulkan-sdk tag for Vulkan-Loader, Vulkan-Tools,
    # SPIRV-Headers, SPIRV-Tools and glslang. Refresh all six hashes.
    nvchecker = {
      source = "git",
      git = "https://github.com/KhronosGroup/Vulkan-Headers.git",
      include_regex = "vulkan-sdk-\\d+\\.\\d+\\.\\d+\\.\\d+",
      prefix = "vulkan-sdk-",
    },
    version | default = "1.4.370.0",
    name = "vulkan-headers-src-%{version}",
    tag = "Source",
    object_hash | default = "e5c30210ffe513138552c12f5e3cc98224c9982df6ed93a4b7c76e7a8524ac1e",
    origin = {
      tag = "Http",
      url = "https://github.com/KhronosGroup/Vulkan-Headers/archive/refs/tags/vulkan-sdk-%{version}.tar.gz",
    },
  }
  in

  # Header-only (+ registry + CMake package config), consumed by vulkan-loader,
  # Mesa's venus/zink, and vulkan-tools. Built with the Cmake builder, which
  # bakes in -DCMAKE_INSTALL_PREFIX=/usr -DCMAKE_BUILD_TYPE=Release and installs
  # into the overlay root; no extra flags needed.
  let vulkan_headers = {
    name = "vulkan-headers-%{inputs.source.version}",
    tag = "Cmake",
    deps = {
      build = [],
      runtime = [],
    },
    config = {},
    inputs = {
      source = pkgs.vulkan_headers_src,
    },
  }
  in

  {
    include [
      vulkan_headers_src,
      vulkan_headers,
    ],
  }
