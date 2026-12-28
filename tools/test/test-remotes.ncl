let { mk_remote_module, .. } = import "../../config/repositories-lib.ncl" in
[
  mk_remote_module {
    name = "cloud",
    host = "storage.example.org",
    bucket = "bobr",
    region = "north",
    data_addressing = 'VirtualHosted,
    trusted_keys_pem = ["cloud key"],
  },
  mk_remote_module {
    name = "lab",
    host = "lab.example.org",
    port = 7070,
    bucket = "bobr",
    region = "us-east-1",
    data_addressing = 'PathStyle,
    trusted_keys_pem = ["lab key"],
    ca_bundle_pem = "lab CA",
  },
]
