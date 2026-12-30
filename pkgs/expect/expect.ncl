fun pkgs =>
  # Configure version and hash through pkgs.expect_src.
  let expect_src = {
    nvchecker = {
      source = "regex",
      url = "https://sourceforge.net/projects/expect/best_release.json",
      regex = "expect-?([0-9.]+)\\.tar\\.gz",
    },
    version | default = "5.45.4",
    name = "expect-src-%{version}",
    tag = "Source",
    object_hash | default = "49a7da83b0bdd9f46d04a04deec19c7767bb9a323e40c4781f89caf760b92c34",
    origin = {
      tag = "Http",
      url = [
        "https://downloads.sourceforge.net/project/expect/Expect/%{version}/expect%{version}.tar.gz",
        "https://sourceforge.net/projects/expect/files/Expect/%{version}/expect%{version}.tar.gz/download",
      ],
    },
  }
  in

  # AGENTS: The LFS Tcl 9 port includes the previous GCC 15 fixes.
  let expect_tcl9_patch = {
    name = "expect-tcl9-patch",
    tag = "Source",
    object_hash = "33787d250dc5ae242146342dbd757a3f00573147eb5a541ff86b6f10153849d6",
    origin = {
      tag = "Http",
      url = "https://www.linuxfromscratch.org/patches/downloads/expect/expect-5.45.4-tcl9-1.patch",
    },
  }
  in

  let expect = {
    name = "expect-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [
        pkgs.tcl,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.tcl,
      ],
    },
    config = {
      configure_args = [
        "--with-tcl=/usr/lib",
        "--enable-shared",
        "--disable-rpath",
        "--mandir=/usr/share/man",
        "--with-tclinclude=/usr/include",
      ],
      post_install = {
        name = "link_libexpect",
        run_as = "root",
        argv = [
          "ln",
          "-sfv",
          "expect%{inputs.source.version}/libexpect%{inputs.source.version}.so",
          "/usr/lib/libexpect%{inputs.source.version}.so",
        ],
      },
    },
    inputs = {
      source = pkgs.expect_src,
      # input name matches ^patch, so the synthetic builder applies it
      # (patch -Np1 in the source root) during source preparation.
      patch_tcl9 = expect_tcl9_patch,
    },
  }
  in

  {
    include [
      expect,
      expect_src,
    ],
  }
