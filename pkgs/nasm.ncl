# NASM (Netwide Assembler) -- a BUILD tool only. mozjs/SpiderMonkey's configure
# probes for it; it never ships in a runtime rootfs. Plain autotools, so the
# `Autotools` synthetic builder handles it out of the box.
# Configure version and hash through `pkgs.nasm_src`.
fun pkgs =>
  let nasm_src = {
    nvchecker = {
      source = "git",
      git = "https://github.com/netwide-assembler/nasm.git",
      include_regex = "nasm-\\d+(?:\\.\\d+)+",
      prefix = "nasm-",
    },
    version | default = "3.02",
    name = "nasm-src-%{version}",
    tag = "Source",
    object_hash | default = "87336eba53b4acfe917424ab5d500d2b0054d9f5148d35c2273ccf2cfb712f0d",
    origin = {
      tag = "Http",
      url = "https://www.nasm.us/pub/nasm/releasebuilds/%{version}/nasm-%{version}.tar.xz",
    },
  }
  in

  let nasm = {
    name = "nasm-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [pkgs.zlib],
      runtime = [
        pkgs.c_runtime,
        pkgs.zlib,
      ],
    },
    config = {},
    inputs = {
      source = pkgs.nasm_src,
    },
  }
  in

  {
    include [
      nasm_src,
      nasm,
    ],
  }
