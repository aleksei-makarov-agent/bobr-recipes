fun pkgs =>
  let freetype_src = {
    nvchecker = {
      source = "git",
      git = "https://gitlab.freedesktop.org/freetype/freetype.git",
      include_regex = "VER-\\d+-\\d+(?:-\\d+)?",
      prefix = "VER-",
      from_pattern = "-",
      to_pattern = ".",
    },
    version | default = "2.15.0",
    name = "freetype-src-%{version}",
    tag = "Source",
    object_hash | default = "93cd47eb719c325107f2d3cf087d06299e944c3b48a40b55537302304dea1dd5",
    origin = {
      tag = "Http",
      # SourceForge is freetype's other upstream home. Use the canonical project
      # path, as the other SF-hosted recipes do: the short
      # downloads.sourceforge.net/freetype/ form serves an HTML interstitial the
      # downloader can save by mistake.
      url = [
        "https://download.savannah.gnu.org/releases/freetype/freetype-%{version}.tar.xz",
        "https://downloads.sourceforge.net/project/freetype/freetype2/%{version}/freetype-%{version}.tar.xz",
        "https://sourceforge.net/projects/freetype/files/freetype2/%{version}/freetype-%{version}.tar.xz/download",
        "https://tarballs.nixos.org/sha256/%{object_hash}",
      ],
    },
  }
  in

  # harfbuzz is disabled to break the freetype<->harfbuzz cycle (we don't build
  # harfbuzz for the Weston bring-up); brotli off. png/zlib/bzip2 enabled.
  let freetype = {
    name = "freetype-%{inputs.source.version}",
    tag = "Meson",
    deps = {
      build = [
        pkgs.zlib,
        pkgs.libpng,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.zlib,
        pkgs.libpng,
      ],
    },
    config = {
      setup_args = [
        "--buildtype=release",
        "--libdir=/usr/lib",
        "--wrap-mode=nodownload",
        "-Dharfbuzz=disabled",
        "-Dbrotli=disabled",
        "-Dpng=enabled",
        "-Dzlib=system",
        # bzip2 ships no pkg-config file, so with --wrap-mode=nodownload it
        # can't be found; it is only needed for bzip2-compressed PCF fonts,
        # which we don't use (TTF only).
        "-Dbzip2=disabled",
      ],
    },
    inputs = {
      source = pkgs.freetype_src,
    },
  }
  in

  {
    include [
      freetype_src,
      freetype,
    ],
  }
