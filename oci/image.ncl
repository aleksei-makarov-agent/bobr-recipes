fun _pkgs =>
  let oci_buildpack_deps_image = {
    name = "oci-buildpack-deps-image",
    tag = "Source",
    object_hash = "f6b819c1789a51a20715e284c052b020c7805ca104be4aef7a9f61d04427c486",
    origin = {
      tag = "OciRegistry",
      image = "docker.io/library/buildpack-deps:trixie",
      # AGENTS: Follow the Debian stable alias in docker-library/official-images
      # (library/buildpack-deps). Pin the index, not its amd64 child manifest.
      digest = "sha256:9ee2912b56201d736f585ef31f2ded84cd003b072c500d771d754d02c7f66dcc",
      platform = { os = "linux", architecture = "amd64" },
    },
  }
  in

  {
    include [oci_buildpack_deps_image],
  }
