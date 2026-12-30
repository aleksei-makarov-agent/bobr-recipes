# Little CMS 2 -- color management engine, needed by colord and mutter. Core
# library only (jpeg/tiff/zlib utilities off, no external deps). `version`/
# `source_object_hash` are node fields (overridable), as in linux.ncl.
fun pkgs =>
  let lcms2_src = {
    nvchecker = {
      source = "git",
      git = "https://github.com/mm2/Little-CMS.git",
      include_regex = "lcms\\d+(?:\\.\\d+)+",
      prefix = "lcms",
    },
    version | default = "2.20",
    name = "lcms2-src-%{version}",
    tag = "Source",
    object_hash | default = "18ff5504fa9cc8a2b1f3591180d90ead16c8a2ea78e530523b46eab70e1ca6b9",
    origin = {
      tag = "Http",
      url = "https://github.com/mm2/Little-CMS/releases/download/lcms%{version}/lcms2-%{version}.tar.gz",
    },
  }
  in

  let lcms2 = {
    name = "lcms2-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [],
      runtime = [
        pkgs.c_runtime,
      ],
    },
    config = {
      configure_args = [
        "--disable-static",
        "--without-jpeg",
        "--without-tiff",
        "--without-zlib",
      ],
    },
    inputs = {
      source = pkgs.lcms2_src,
    },
  }
  in

  {
    include [
      lcms2_src,
      lcms2,
    ],
  }
