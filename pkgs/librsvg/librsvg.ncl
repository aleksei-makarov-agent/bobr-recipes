# GNOME Shell imports Rsvg-2.0 and loads SVG icons via GdkPixbuf.
# Meson invokes cargo-c for the C library. Keep Cargo.lock and the
# vendored crates in sync with the upstream release.
let recipe = import "../../recipe-lib.ncl" in
let cargo = import "../../cargo.ncl" in
let series = recipe.version_prefix 2 in

fun pkgs =>
  let matching_version = cargo.matching_version "librsvg" in

  let librsvg_src = {
    nvchecker = {
      source = "git",
      git = "https://gitlab.gnome.org/GNOME/librsvg.git",
      include_regex = "\\d+\\.\\d+\\.(?!9\\d)\\d+",
    },
    version | default = "2.63.5",
    name = "librsvg-src-%{version}",
    tag = "Source",
    object_hash
      | default
      = "66c5f04477d5a7b12da2d14fc7d7f4773b43ad3db77746d97d5d4c53c9858b2d",
    origin = {
      tag = "Http",
      url = "https://download.gnome.org/sources/librsvg/%{series version}/librsvg-%{version}.tar.xz",
    },
  }
  in

  let librsvg_crates = {
    version | default = "2.63.5",
    cargo_lock | default = import "Cargo.lock" as 'Toml,
    name = "librsvg-crates-%{version}",
    tag = "Bundle",
    config = {},
    inputs = cargo.vendor_inputs cargo_lock,
  }
  in

  # Both cargo metadata and Meson use this offline vendor directory.
  let vendor_crates_step = {
    name = "bobr_vendor_crates",
    run_as = "build-user",
    cwd = "@{build}",
    argv = [
      "/bin/sh",
      "-ec",
      m%%"
        vendor="$BOBR_BUILD_DIR/vendor"
        mkdir -p "$vendor"
        for crate in "@{crates}"/*; do
          tmp="$(mktemp -d)"
          tar -C "$tmp" -xf "$crate"
          top="$(ls "$tmp")"
          mv "$tmp/$top" "$vendor/$top"
          rmdir "$tmp"
          sha="$(sha256sum "$crate" | cut -d' ' -f1)"
          printf '{"files":{},"package":"%s"}' "$sha" > "$vendor/$top/.cargo-checksum.json"
        done
        mkdir -p "$BOBR_BUILD_DIR/.cargo"
        cat > "$BOBR_BUILD_DIR/.cargo/config.toml" <<EOF
        [source.crates-io]
        replace-with = "vendored-sources"

        [source.vendored-sources]
        directory = "$vendor"

        [net]
        offline = true
        EOF
      "%%,
    ],
  }
  in

  let librsvg = {
    name = "librsvg-%{matching_version inputs.source.version inputs.crates.version}",
    tag = "Meson",
    deps = {
      build = [
        pkgs.rust_bin,
        pkgs.cargo_c,
        pkgs.cairo,
        pkgs.gdk_pixbuf,
        pkgs.pango,
        pkgs.harfbuzz,
        pkgs.freetype,
        pkgs.glib,
        pkgs.libxml2,
        pkgs.gobject_introspection,
        # g-ir-scanner imports distutils (gone in 3.13); setuptools provides it.
        pkgs.python_setuptools,
        pkgs.python,
        pkgs.gettext,
        pkgs.pkgconf,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.glib,
        pkgs.cairo,
        pkgs.gdk_pixbuf,
        pkgs.pango,
        pkgs.harfbuzz,
        pkgs.libxml2,
      ],
    },
    config = {
      env = {
        CARGO_HOME = "@{build}/.cargo",
      },
      setup_args = [
        "--buildtype=release",
        "--libdir=lib",
        "--default-library=shared",
        "-Dintrospection=enabled",
        "-Dpixbuf=enabled",
        # Meson's DESTDIR install leaves loaders.cache to gnome-finalize.
        "-Dpixbuf-loader=enabled",
        "-Drsvg-convert=enabled",
        "-Dvala=disabled",
        "-Ddocs=disabled",
        "-Dtests=false",
      ],
      pre_configure = [vendor_crates_step, cargo.verify_lock_step],
    },
    inputs = {
      source = pkgs.librsvg_src,
      crates = pkgs.librsvg_crates,
    },
  }
  in

  {
    include [
      librsvg_src,
      librsvg_crates,
      librsvg,
    ],
  }
