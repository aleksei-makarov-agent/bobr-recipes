# ICU4C (International Components for Unicode) -- the i18n library mozjs links
# for the ECMAScript `Intl` API (collation, date/number formatting, locale data,
# etc.). Built as a system library so mozjs can use --with-system-icu instead of
# its bundled copy; a runtime dependency of mozjs (and thus of gjs/gnome-shell).
#
# Configure version and hash through `pkgs.icu_src`.
fun pkgs =>
  let icu_src = {
    nvchecker = {
      source = "git",
      git = "https://github.com/unicode-org/icu.git",
      include_regex = "release-\\d+(?:[.-]\\d+)+",
      prefix = "release-",
      from_pattern = "-",
      to_pattern = ".",
    },
    version | default = "79.1",
    name = "icu-src-%{version}",
    tag = "Source",
    object_hash | default = "06fa63ecb521048f8082f12ad988f6b678d90cbd88aafce24cbc94902b191d99",
    origin = {
      tag = "Http",
      url = "https://github.com/unicode-org/icu/releases/download/release-%{version}/icu4c-%{version}-sources.tgz",
    },
  }
  in

  let icu = {
    name = "icu-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [],
      runtime = [
        pkgs.c_runtime,
        # ICU is C++, so libicu*.so link libstdc++/libgcc_s.
        pkgs.gcc_libstdcxx,
      ],
    },
    config = {
      source_subdir = "source",
      configure_args = [
        "--disable-static",
        "--enable-shared",
        "--disable-samples",
        "--disable-tests",
        # usrmerge: /usr/sbin is a symlink to bin, and ICU installs some data
        # tools (gennorm2, icupkg, ...) to sbindir -- send them to /usr/bin or
        # the sbin directory clashes with the symlink in a TreeMerge.
        "--sbindir=/usr/bin",
      ],
    },
    inputs = {
      source = pkgs.icu_src,
    },
  }
  in

  {
    include [
      icu_src,
      icu,
    ],
  }
