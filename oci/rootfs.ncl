fun pkgs =>
  let oci_buildpack_deps_rootfs = {
    name = "oci-buildpack-deps-rootfs",
    tag = "OciExtract",
    config = {},
    inputs = {
      image = pkgs.oci_buildpack_deps_image,
    },
  }
  in

  {
    include [oci_buildpack_deps_rootfs],
  }
