fun pkgs =>
  let docbook_xsl_src = {
    nvchecker = {
      source = "git",
      git = "https://github.com/docbook/xslt10-stylesheets.git",
      include_regex = "release/\\d+(?:\\.\\d+)+",
      prefix = "release/",
    },
    version | default = "1.79.2",
    name = "docbook-xsl-src-%{version}",
    tag = "Source",
    object_hash | default = "f89425b44e48aad24319a2f0d38e0cb6059fdc7dbaf31787c8346c748175ca8e",
    origin = {
      tag = "Http",
      url = "https://github.com/docbook/xslt10-stylesheets/releases/download/release%2F%{version}/docbook-xsl-nons-%{version}.tar.gz",
    },
  }
  in

  let docbook_xsl = {
    name = "docbook-xsl-%{inputs.source.version}",
    tag = "SandboxInstallDeps",
    deps = {
      build = [pkgs.coreutils, pkgs.tar, pkgs.gzip, pkgs.libxml2],
      runtime = [],
    },
    config = {
      steps = [
        {
          name = "install",
          run_as = "root",
          cwd = "@{build}",
          argv = [
            "/bin/sh",
            "-ec",
            m%"
              dir=/usr/share/xml/docbook-xsl
              install -d "$dir"
              tar -xf "@{source}" --strip-components=1 --no-same-owner -C "$dir"
              # The upstream catalog only maps cdn.docbook.org, not the
              # traditional URL used by systemd and other DocBook 4 sources.
              url=http://docbook.sourceforge.net/release/xsl/current/
              xmlcatalog --noout --add rewriteURI "$url" ./ \
                --add rewriteSystem "$url" ./ "$dir/catalog.xml"
            "%
          ],
        },
      ],
      script_config = {},
    },
    inputs = { source = pkgs.docbook_xsl_src },
  }
  in

  { include [docbook_xsl_src, docbook_xsl] }
