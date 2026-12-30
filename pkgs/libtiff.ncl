# libtiff -- TIFF codec. GTK4 links it directly for its GDK TIFF texture loader
# (png/tiff/jpeg loaders are built into gdk in GTK4, no toggle to skip tiff).
# Only zlib + jpeg codecs; other optional codecs and the C++ wrapper are off.
# Configure version and hash through `pkgs.libtiff_src`.
fun pkgs =>
  let libtiff_src = {
    nvchecker = {
      source = "git",
      git = "https://gitlab.com/libtiff/libtiff.git",
      include_regex = "v\\d+(?:\\.\\d+)+",
      prefix = "v",
    },
    version | default = "4.7.2",
    name = "libtiff-src-%{version}",
    tag = "Source",
    object_hash | default = "4996f0c4f93094719b1ca5c6279b20e588773ba8a247533e486416fb662ddb88",
    origin = {
      tag = "Http",
      url = "https://download.osgeo.org/libtiff/tiff-%{version}.tar.xz",
    },
  }
  in

  let libtiff = {
    name = "libtiff-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [
        pkgs.zlib,
        pkgs.libjpeg_turbo,
        pkgs.pkgconf,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.zlib,
        pkgs.libjpeg_turbo,
      ],
    },
    config = {
      configure_args = [
        "--disable-static",
        "--enable-zlib",
        "--enable-jpeg",
        "--disable-old-jpeg",
        "--disable-lzma",
        "--disable-zstd",
        "--disable-webp",
        "--disable-jbig",
        "--disable-lerc",
        "--disable-libdeflate",
        "--disable-cxx",
      ],
    },
    inputs = {
      source = pkgs.libtiff_src,
    },
  }
  in

  {
    include [
      libtiff_src,
      libtiff,
    ],
  }
