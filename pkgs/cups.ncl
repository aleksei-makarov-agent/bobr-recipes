# CUPS (client library + headers) -- gnome-control-center's Printers panel links
# against libcups and requires cups.h/ppd.h (a hard dependency: meson.build
# asserts CUPS >= 1.4). We only need the client library and its pkg-config file,
# so the scheduler-side extras (Avahi mDNS, systemd activation, PAM, the web UI
# languages) are turned off. TLS is provided by OpenSSL.
# Configure version and hash through `pkgs.cups_src`.
fun pkgs =>
  let cups_src = {
    nvchecker = {
      source = "git",
      git = "https://github.com/OpenPrinting/cups.git",
      include_regex = "v\\d+(?:\\.\\d+)+",
      prefix = "v",
    },
    version | default = "2.4.21",
    name = "cups-src-%{version}",
    tag = "Source",
    object_hash | default = "7ec48cf2a818266a31f8c38cb4c986c689f7776605de83b352a55e7281bea70f",
    origin = {
      tag = "Http",
      url = "https://github.com/OpenPrinting/cups/releases/download/v%{version}/cups-%{version}-source.tar.gz",
    },
  }
  in

  let cups = {
    name = "cups-%{inputs.source.version}",
    tag = "Autotools",
    deps = {
      build = [
        pkgs.zlib,
        pkgs.openssl,
        pkgs.libxcrypt,
        pkgs.pkgconf,
      ],
      runtime = [
        pkgs.c_runtime,
        pkgs.gcc_libstdcxx,
        pkgs.zlib,
        pkgs.openssl,
        pkgs.libxcrypt_libs,
      ],
    },
    config = {
      # CUPS ships its Makefiles in-tree (configure only generates Makedefs);
      # it does not support a separate build directory.
      in_tree = true,
      configure_args = [
        "--libdir=/usr/lib",
        # merged-usr: /usr/sbin is a symlink to bin, so the daemon binaries must
        # install into /usr/bin, not a real /usr/sbin directory.
        "--sbindir=/usr/bin",
        "--with-tls=openssl",
        "--disable-avahi",
        "--disable-systemd",
        "--disable-pam",
        "--disable-dbus",
        "--disable-libusb",
        "--without-rundir",
      ],
    },
    inputs = {
      source = pkgs.cups_src,
    },
  }
  in

  {
    include [
      cups_src,
      cups,
    ],
  }
