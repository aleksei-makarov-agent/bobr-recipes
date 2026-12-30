# NSPR -- Netscape Portable Runtime. Mozilla's platform-abstraction library;
# NSS builds on it, and evolution-data-server's camel links both (camel.c uses
# NSPR threading and the NSS certificate database unconditionally). Autotools,
# but configure lives in the nspr/ subdirectory of the tarball.
# Configure version and hash through `pkgs.nspr_src`.
fun pkgs =>
  let nspr_src = {
    nvchecker = {
      source = "regex",
      url = "https://ftp.mozilla.org/pub/nspr/releases/",
      regex = "/v(\\d+(?:\\.\\d+)+)/",
    },
    version | default = "4.41",
    name = "nspr-src-%{version}",
    tag = "Source",
    object_hash | default = "c562b8ddfe93704b7dc077be013f01448fdc6c124b1821c0f10471a71cb2e9e6",
    origin = {
      tag = "Http",
      url = "https://ftp.mozilla.org/pub/nspr/releases/v%{version}/src/nspr-%{version}.tar.gz",
    },
  }
  in

  let nspr = {
    name = "nspr-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [],
      runtime = [
        pkgs.c_runtime,
      ],
    },
    config = {
      source_subdir = "nspr",
      configure_args = [
        "--enable-optimize",
        "--disable-debug",
        "--enable-64bit",
      ],
    },
    inputs = {
      source = pkgs.nspr_src,
      # NSPR bakes the wall-clock build time into its libraries; make it derive
      # the build time from SOURCE_DATE_EPOCH so the output is reproducible.
      # Applied by the synthetic builder (input key matches ^patch).
      patch_source_date_epoch = {
        name = "nspr-source-date-epoch-patch",
        tag = "Source",
        object_hash = import "nspr-source-date-epoch.patch.fsobj-hash" as 'Text,
        origin = {
          tag = "RecipePath",
          path = "pkgs/nspr/nspr-source-date-epoch.patch",
        },
      },
    },
  }
  in

  {
    include [
      nspr_src,
      nspr,
    ],
  }
