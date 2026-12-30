fun pkgs =>
  let docbook_xml_src = {
    nvchecker = {
      source = "regex",
      url = "https://archive.docbook.org/xml/",
      regex = "(4[\\d.]+)/",
    },
    version | default = "4.5",
    name = "docbook-xml-src-%{version}",
    tag = "Source",
    object_hash | default = "4e4e037a2b83c98c6c94818390d4bdd3f6e10f6ec62dd79188594e26190dc7b4",
    origin = {
      tag = "Http",
      url = "https://archive.docbook.org/xml/%{version}/docbook-xml-%{version}.zip",
    },
  }
  in

  let docbook_xml = {
    name = "docbook-xml-%{inputs.source.version}",
    tag = "SandboxInstallDeps",
    deps = {
      build = [pkgs.python],
      runtime = [],
    },
    config = {
      steps = [
        {
          name = "install",
          run_as = "root",
          cwd = "@{build}",
          argv = ["/usr/bin/python3", "-m", "zipfile", "-e", "@{source}", "/usr/share/xml/docbook"],
        },
      ],
      script_config = {},
    },
    inputs = { source = pkgs.docbook_xml_src },
  }
  in

  { include [docbook_xml_src, docbook_xml] }
