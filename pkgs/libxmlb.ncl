# libxmlb -- library for querying compiled XML documents (a binary blob format).
# A dependency of AppStream (it stores the metadata pool as an xmlb blob). Meson
# build; links glib, liblzma (xz) and libzstd for the compressed blobs. The CLI
# tool, gtk-doc, introspection, the Snowball stemmer and tests are off.
# Configure version and hash through `pkgs.libxmlb_src`.
fun pkgs =>
  let libxmlb_src = {
    nvchecker = {
      source = "git",
      git = "https://github.com/hughsie/libxmlb.git",
      include_regex = "\\d+(?:\\.\\d+)+",
    },
    version | default = "0.3.30",
    name = "libxmlb-src-%{version}",
    tag = "Source",
    object_hash | default = "2cb894b873aac5fc9e9b6228d4e795f7236d16e429ed2de8f95179a131be3a68",
    origin = {
      tag = "Http",
      url = "https://github.com/hughsie/libxmlb/releases/download/%{version}/libxmlb-%{version}.tar.xz",
    },
  }
  in

  let libxmlb = {
    name = "libxmlb-%{inputs.source.version}",
    tag = "Meson",
    deps = {
      build = [
        pkgs.glib,
        pkgs.xz,
        pkgs.zstd,
        pkgs.python,
        pkgs.gettext,
        pkgs.pkgconf,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.glib,
        pkgs.xz,
        pkgs.zstd,
      ],
    },
    config = {
      setup_args = [
        "--buildtype=release",
        "--libdir=/usr/lib",
        "-Dgtkdoc=false",
        "-Dintrospection=false",
        "-Dtests=false",
        "-Dstemmer=false",
        "-Dcli=false",
        "-Dlzma=enabled",
        "-Dzstd=enabled",
      ],
    },
    inputs = {
      source = pkgs.libxmlb_src,
    },
  }
  in

  {
    include [
      libxmlb_src,
      libxmlb,
    ],
  }
