fun pkgs =>
  let spirv_headers_llvm_src = {
    version
      | default
      = "5c6004e758e0c80185ef2cee93ae5c10fa342a5b",
    name = "spirv-headers-llvm-src-%{version}",
    tag = "Source",
    object_hash
      | default
      = "cc1bdb9d3ecee75c00eab4e60387909d27152ec5f13ac928ee984ae952b6f70c",
    origin = {
      tag = "Http",
      url = "https://github.com/KhronosGroup/SPIRV-Headers/archive/%{version}.tar.gz",
    },
  }
  in

  # SPIRV-LLVM-Translator pins an exact headers revision independently from
  # the Vulkan SDK. Keep that build-only input separate from the SDK-aligned
  # public spirv_headers package.
  let spirv_headers_llvm = {
    name = "spirv-headers-llvm-%{inputs.source.version}",
    tag = "Cmake",
    deps = {
      build = [],
      runtime = [],
    },
    config = {},
    inputs = {
      source = pkgs.spirv_headers_llvm_src,
    },
  }
  in

  {
    include [
      spirv_headers_llvm_src,
      spirv_headers_llvm,
    ],
  }
