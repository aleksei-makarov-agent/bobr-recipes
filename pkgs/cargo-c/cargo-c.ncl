# Build-only cargo-c subcommands for the librsvg Meson build.
let cargo = import "../../cargo.ncl" in
let ref_version = std.string.replace "+" "_" in
fun pkgs =>
  let matching_version = cargo.matching_version "cargo-c" in

  let cargo_c_src = {
    nvchecker = {
      source = "cratesio",
      cratesio = "cargo-c",
    },
    version | default = "0.10.28+cargo-0.101.0",
    name = "cargo-c-src-%{ref_version version}",
    tag = "Source",
    object_hash
      | default
      = "489d4becd9fa75bf5b50af47267c88d2dcc6206a2850dc1f4f59d5e37d11e9c1",
    origin = {
      tag = "Http",
      url = "https://static.crates.io/crates/cargo-c/cargo-c-%{version}.crate",
    },
  }
  in

  let cargo_c_crates = {
    version | default = "0.10.28+cargo-0.101.0",
    cargo_lock | default = import "Cargo.lock" as 'Toml,
    name = "cargo-c-%{ref_version version}-crates",
    tag = "Bundle",
    config = {},
    inputs = cargo.vendor_inputs cargo_lock,
  }
  in

  let cargo_c = {
    name = "cargo-c-%{ref_version (matching_version inputs.source.version inputs.crates.version)}",
    tag = "Cargo",
    config = {},
    deps = {
      build = [pkgs.curl, pkgs.openssl, pkgs.pkgconf, pkgs.zlib],
      runtime = [
        pkgs.c_runtime,
        pkgs.curl,
        pkgs.openssl,
        pkgs.zlib,
      ],
    },
    inputs = {
      source = pkgs.cargo_c_src,
      crates = pkgs.cargo_c_crates,
    },
  }
  in

  {
    include [
      cargo_c_src,
      cargo_c_crates,
      cargo_c,
    ],
  }
