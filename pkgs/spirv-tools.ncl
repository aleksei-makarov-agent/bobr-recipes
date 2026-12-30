fun pkgs =>
  let spirv_tools_src = {
    version | default = pkgs.vulkan_headers_src.version,
    name = "spirv-tools-src-%{version}",
    tag = "Source",
    object_hash
      | default
      = "0be17a836252c1337b9a9a77a77d3d9fcc7bf6f6c9b13b8c5106639b96a838a7",
    origin = {
      tag = "Http",
      url = "https://github.com/KhronosGroup/SPIRV-Tools/archive/refs/tags/vulkan-sdk-%{version}.tar.gz",
    },
  }
  in

  # libclc's SPIR-V backend needs spirv-link, while Mesa also benefits from
  # keeping the complete matching SDK tool set available at build time.
  let spirv_tools = {
    name = "spirv-tools-%{inputs.source.version}",
    tag = "Cmake",
    deps = {
      build = [
        pkgs.spirv_headers,
        pkgs.python,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.gcc_libstdcxx,
      ],
    },
    config = {
      cmake_args = [
        "-DSPIRV-Headers_SOURCE_DIR=/usr",
        "-DSPIRV_SKIP_TESTS=ON",
        "-DSPIRV_WERROR=OFF",
        "-DBUILD_SHARED_LIBS=OFF",
        "-DCMAKE_INSTALL_LIBDIR=lib",
      ],
      post_install = {
        name = "check_install",
        run_as = "root",
        argv = [
          "/bin/sh",
          "-ec",
          m%"
            /usr/bin/spirv-link --version
            test -s /usr/lib/libSPIRV-Tools.a
            test -s /usr/lib/pkgconfig/SPIRV-Tools.pc
          "%,
        ],
      },
    },
    inputs = {
      source = pkgs.spirv_tools_src,
    },
  }
  in

  {
    include [
      spirv_tools_src,
      spirv_tools,
    ],
  }
