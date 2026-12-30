# SPIR-V builtins for OpenCL consumers. Keep the 64-bit Mesa target and
# the pkg-config interface independently of which drivers are enabled.
#
# Build libclc through LLVM's standalone runtimes entry point. This consumes
# the matched prebuilt LLVM tools without importing LLVMExports.cmake, whose
# upstream package describes every large standalone LLVM executable.
let recipe = import "../recipe-lib.ncl" in

fun pkgs =>
  let libclc_src = {
    version | default = pkgs.llvm_bin.inputs.source.version,
    name = "libclc-src-%{version}",
    tag = "Source",
    object_hash
      | default
      = "3c29e3e3f31b01df916fabbbf3590bb1901e6e88f96daa1891f9722a33916433",
    origin = {
      tag = "Http",
      url = "https://github.com/llvm/llvm-project/releases/download/llvmorg-%{version}/llvm-project-%{version}.src.tar.xz",
    },
  }
  in

  let checked_version = fun source_version =>
    let llvm_version = pkgs.llvm_bin.inputs.source.version in
    let translator_version = pkgs.spirv_llvm_translator.inputs.source.version in
    if source_version != llvm_version then
      std.fail_with "libclc: source version '%{source_version}' must match LLVM toolchain version '%{llvm_version}'"
    else if recipe.version_prefix 2 source_version != recipe.version_prefix 2 translator_version then
      std.fail_with "libclc: LLVM release series '%{recipe.version_prefix 2 source_version}' must match SPIR-V translator release series '%{recipe.version_prefix 2 translator_version}'"
    else
      source_version
  in

  let libclc = {
    name = "libclc-%{checked_version inputs.source.version}",
    tag = "Cmake",
    deps = {
      build = [
        pkgs.llvm_bin,
        pkgs.python,
        pkgs.spirv_llvm_translator,
      ],
      runtime = [],
    },
    config = {
      source_subdir = "runtimes",
      cmake_args = [
        "-DLLVM_ENABLE_RUNTIMES=libclc",
        "-DLLVM_INCLUDE_TESTS=OFF",
        "-DLLVM_INCLUDE_DOCS=OFF",
        "-DLLVM_PACKAGE_VERSION=%{checked_version inputs.source.version}",
        # AGENTS: LLVM 23 builds one triple at a time and defaults the
        # OpenCL compiler to the host C compiler, which here is GCC.
        "-DCMAKE_CLC_COMPILER=/usr/bin/clang",
        "-DLLVM_NATIVE_TOOL_DIR=/usr/bin",
        "-DLLVM_DEFAULT_TARGET_TRIPLE=spirv64-unknown-unknown",
        "-DLIBCLC_USE_SPIRV_BACKEND=OFF",
      ],
      post_install = {
        name = "check_install",
        run_as = "root",
        argv = [
          "/bin/sh",
          "-ec",
          m%"
            # LLVM 23 installs by triple and no longer supplies libclc.pc.
            # Keep the distribution layout for pkg-config consumers.
            clang_dir=/usr/lib/clang/%{recipe.version_prefix 1 (checked_version inputs.source.version)}
            install -d /usr/share/clc /usr/share/pkgconfig
            ln "$clang_dir/lib/spirv64-unknown-unknown/libclc.spv" \
              /usr/share/clc/spirv64-mesa3d-.spv
            printf '%s\n' 'libexecdir=/usr/share/clc' '' \
              'Name: libclc' 'Description: OpenCL C builtins' \
              'Version: %{checked_version inputs.source.version}' \
              'Libs: -L${libexecdir}' > /usr/share/pkgconfig/libclc.pc

            test -s /usr/share/pkgconfig/libclc.pc
            test -s /usr/share/clc/spirv64-mesa3d-.spv
          "%,
        ],
      },
    },
    inputs = {
      source = pkgs.libclc_src,
    },
  }
  in

  {
    include [
      libclc_src,
      libclc,
    ],
  }
