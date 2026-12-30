fun pkgs =>
  let perl_file_sharedir_src = {
    nvchecker = {
      source = "regex",
      url = "https://fastapi.metacpan.org/v1/release/File-ShareDir",
      regex = "\"archive\"\\s*:\\s*\"File-ShareDir-(\\d+(?:\\.\\d+)+)\\.tar\\.gz\"",
    },
    version | default = "1.118",
    name = "perl-file-sharedir-src-%{version}",
    tag = "Source",
    object_hash
      | default
      = "3bb2a20ba35df958dc0a4f2306fc05d903d8b8c4de3c8beefce17739d281c958",
    origin = {
      tag = "Http",
      url = "https://cpan.metacpan.org/authors/id/R/RE/REHSACK/File-ShareDir-%{version}.tar.gz",
    },
  }
  in

  let perl_file_sharedir = {
    name = "perl-file-sharedir-%{inputs.source.version}",
    tag = "PerlModule",
    deps = {
      build = [pkgs.perl_file_sharedir_install, pkgs.perl_class_inspector],
      runtime = [
        pkgs.perl,
        pkgs.perl_class_inspector,
      ],
    },
    config = {},
    inputs = {
      source = pkgs.perl_file_sharedir_src,
    },
  }
  in

  { include [perl_file_sharedir_src, perl_file_sharedir] }
