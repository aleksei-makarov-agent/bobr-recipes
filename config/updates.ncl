# Project only public source metadata. Never serialize the package graph.
let contracts = import "../recipe-contract.ncl" in
fun pkgs =>
  let sources = std.record.filter (fun _ s => s.tag == "Source") pkgs in
  let managed = std.record.filter (fun _ s => std.record.has_field "nvchecker" s) sources in
  let entries = std.record.map (fun _ s => (s | contracts.source_recipe).nvchecker) managed in
  let versions = std.record.map (fun _ s => { version = s.version | String }) managed in
  {
    config =
      std.serialize
        'Toml
        (
          entries
          & {
            __config__ = { oldver = "old.json", newver = "new.json" },
          }
        ),
    old = { version = 2, data = versions },
    unmanaged =
      sources
      |> std.record.filter (fun _ s => !std.record.has_field "nvchecker" s)
      |> std.record.map (fun _ s => if std.record.has_field "version" s then s.version else null),
  }
