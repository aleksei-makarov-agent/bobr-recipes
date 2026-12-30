fun pkgs =>
  let spirv_headers_src = {
    version | default = pkgs.vulkan_headers_src.version,
    name = "spirv-headers-src-%{version}",
    tag = "Source",
    object_hash
      | default
      = "81774784df75dbb93a5eb0561e66e90f656bf412f5ddd232cce7360e13fe0263",
    origin = {
      tag = "Http",
      url = "https://github.com/KhronosGroup/SPIRV-Headers/archive/refs/tags/vulkan-sdk-%{version}.tar.gz",
    },
  }
  in

  # Keep the SPIR-V headers on the same Vulkan SDK release line as the
  # loader, tools, and SPIRV-Tools. Apart from the headers this also installs
  # the registry files and the upstream CMake package metadata.
  let spirv_headers = {
    name = "spirv-headers-%{inputs.source.version}",
    tag = "Cmake",
    deps = {
      build = [],
      runtime = [],
    },
    config = {},
    inputs = {
      source = pkgs.spirv_headers_src,
    },
  }
  in

  {
    include [
      spirv_headers_src,
      spirv_headers,
    ],
  }
