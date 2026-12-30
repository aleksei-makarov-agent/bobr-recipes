let recipe = import "../recipe-lib.ncl" in
# adwaita-icon-theme -- the default GNOME icon theme. Data (icons), but its
# meson build requires gtk4-update-icon-cache at configure time (required:true);
# the actual cache run is skip_if_destdir, so under our DESTDIR install it is
# skipped and the icon cache is produced later by the qemu_gnome_rootfs finalize
# step. Hence gtk4 is a build-only dep.
# Configure version and hash through `pkgs.adwaita_icon_theme_src`.
let branch = recipe.version_prefix 1 in

fun pkgs =>
  let adwaita_icon_theme_src = {
    nvchecker = {
      source = "git",
      git = "https://gitlab.gnome.org/GNOME/adwaita-icon-theme.git",
      include_regex = "\\d+(?:\\.\\d+)+",
    },
    version | default = "51.0",
    name = "adwaita-icon-theme-src-%{version}",
    tag = "Source",
    object_hash | default = "ba561cf3c96305a47179fa5605856ad695c9238ea07f7093aebd9ba80c4e323b",
    origin = {
      tag = "Http",
      url = "https://download.gnome.org/sources/adwaita-icon-theme/%{branch version}/adwaita-icon-theme-%{version}.tar.xz",
    },
  }
  in

  let adwaita_icon_theme = {
    name = "adwaita-icon-theme-%{inputs.source.version}",
    tag = "Meson",
    deps = {
      build = [
        pkgs.gtk4,
      ],
      runtime = [],
    },
    config = {
      setup_args = [
        "--buildtype=release",
      ],
    },
    inputs = {
      source = pkgs.adwaita_icon_theme_src,
    },
  }
  in

  {
    include [
      adwaita_icon_theme_src,
      adwaita_icon_theme,
    ],
  }
