# mozjs / SpiderMonkey -- the JavaScript engine gjs (and thus gnome-shell) embed.
# Built from the full firefox-esr source (only the JS engine) via the standalone
# js/src/configure in an objdir; see mozjs-configure.sh. Uses our prebuilt clang
# (libclang for bindgen), rust (+rustfmt), cbindgen, nasm, and system ICU/zlib.
# The build rootfs is assembled as a closure (base_filesystem + native toolchain
# + these tools) -- no system_rootfs_X.
#
# Configure version and hash through `pkgs.mozjs_src`.
let recipe = import "../../recipe-lib.ncl" in

fun pkgs =>
  let buildscript_mozjs = {
    name = "buildscript-mozjs-configure",
    tag = "Source",
    object_hash = import "mozjs-configure.sh.fsobj-hash" as 'Text,
    origin = {
      tag = "RecipePath",
      path = "pkgs/mozjs/mozjs-configure.sh",
    },
  }
  in

  let mozjs_src = {
    # AGENTS: GJS requires a specific mozjs major version. Use the latest
    # compatible release in that ESR branch, not necessarily the newest Firefox ESR.
    version | default = "140.17.0esr",
    name = "mozjs-src-%{version}",
    tag = "Source",
    object_hash | default = "4d6ed3b18b2069c55bab12d8ba95da6013ac0b036d8a031df8b9f39a25d05c33",
    origin = {
      tag = "Http",
      url = "https://archive.mozilla.org/pub/firefox/releases/%{version}/source/firefox-%{version}.source.tar.xz",
    },
  }
  in

  let step_env = { BOBR_SOURCE_DIR = "@{build}/source" } in

  let mozjs = {
    name = "mozjs-%{inputs.source.version}",
    tag = "SandboxStageDeps",
    deps = {
      # Deps-derived build rootfs (SandboxStageDeps assembles it, no hand-rolled
      # _rootfs): the native toolchain plus our prebuilt clang (libclang for
      # bindgen), rust (+rustfmt), cbindgen, nasm, python, pkgconf and system
      # ICU/zlib -- replacing system_rootfs_X.
      build =
        recipe.native_build_deps pkgs
        @ [
          pkgs.llvm_bin,
          pkgs.rust_bin,
          pkgs.cbindgen,
          pkgs.nasm,
          pkgs.python,
          pkgs.pkgconf,
          pkgs.icu,
          pkgs.zlib,
        ],
      runtime = [
        pkgs.c_runtime,
        pkgs.gcc_libstdcxx,
        pkgs.icu,
        pkgs.zlib,
      ],
    },
    config = {
      steps = [
        recipe.prepare_source_step,
        {
          name = "patch_mozbuild",
          run_as = "build-user",
          cwd = "@{build}/source",
          argv = ["patch", "-p1", "--fuzz=0", "-i", "@{patch_mozbuild}"],
        },
        {
          name = "configure",
          run_as = "build-user",
          cwd = "@{build}",
          argv = ["@{script}", "configure"],
          env = step_env,
        },
        {
          name = "build",
          run_as = "build-user",
          cwd = "@{build}",
          argv = ["@{script}", "build"],
          env = step_env,
        },
        {
          name = "install",
          run_as = "root",
          cwd = "@{build}",
          argv = ["@{script}", "install"],
          env = step_env,
        },
      ],
    },
    inputs = {
      # AGENTS: Mozilla bug 1969769 replaces ast.Str, removed in Python 3.14,
      # in both the ESR 140 moz.build reader and the vendor rewrite tool.
      patch_mozbuild = {
        name = "mozjs-mozbuild-ast-patch",
        tag = "Source",
        object_hash = "02f85d18a1c734b8f3354184c7a35c486a772705f651f9d6ddf20ba5cdaf3621",
        origin = {
          tag = "Http",
          url = "https://github.com/mozilla-firefox/firefox/commit/d497aa4f770ca02f6083e93b94996a8fe32c2ff4.patch",
        },
      },
      script = buildscript_mozjs,
      source = pkgs.mozjs_src,
    },
  }
  in

  {
    include [
      mozjs_src,
      mozjs,
    ],
  }
