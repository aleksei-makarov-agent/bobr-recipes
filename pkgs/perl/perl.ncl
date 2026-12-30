let recipe = import "../../recipe-lib.ncl" in
let br = import "../../build-rootfs.ncl" in
# Perl and its build-only CPAN modules are aggregated here so the package set
# imports only perl/perl.ncl (not each module file individually).
fun pkgs =>
  let buildscript_perl_configure = {
    name = "buildscript-perl-configure",
    tag = "Source",
    object_hash = import "perl-configure.sh.fsobj-hash" as 'Text,
    origin = {
      tag = "RecipePath",
      path = "pkgs/perl/perl-configure.sh",
    },
  }
  in

  let perl_src = {
    nvchecker = {
      source = "git",
      git = "https://github.com/Perl/perl5.git",
      include_regex = "v\\d+\\.\\d*[02468]\\.\\d+",
      prefix = "v",
    },
    version | default = "5.44.0",
    name = "perl-src-%{version}",
    tag = "Source",
    object_hash | default = "505cf43912e9480495c344c70260452e32aa2a73c546a026b3f100053b23ce91",
    origin = {
      tag = "Http",
      url = "https://www.cpan.org/src/5.0/perl-%{version}.tar.xz",
    },
  }
  in

  let perl = {
    name = "perl-%{inputs.source.version}",
    tag = "SandboxStageDeps",
    deps = {
      # Deps-derived build rootfs (SandboxStageDeps assembles it, no hand-rolled
      # _rootfs), replacing the curated system_rootfs_2: the native toolchain
      # (already includes bzip2/xz) plus zlib, which perl's Compress::Zlib links.
      # perl is a default Autotools build dep but not a native-toolchain member,
      # so this closure does not pull perl back in.
      build = br.native_build_deps pkgs @ [pkgs.zlib],
      runtime = [
        pkgs.c_runtime,
        pkgs.bzip2,
        pkgs.zlib,
      ],
    },
    config =
      let step_env = {
        BOBR_SOURCE_DIR = "@{build}/source",
        PERL_API_VERSION = recipe.version_prefix 2 inputs.source.version,
      }
      in
      {
        steps = [
          recipe.prepare_source_step,
          {
            name = "configure",
            run_as = "build-user",
            cwd = "@{build}",
            argv = ["@{script}", "configure"],
            env = step_env,
          },
          {
            name = "build",
            run_as = "build-user",
            cwd = "@{build}",
            argv = ["@{script}", "build"],
            env = step_env,
          },
          {
            name = "install",
            run_as = "root",
            cwd = "@{build}",
            argv = ["@{script}", "install"],
            env = step_env,
          },
        ],
      },
    inputs = {
      script = buildscript_perl_configure,
      source = pkgs.perl_src,
    },
  }
  in

  { include [perl_src, perl] }
  & (import "perl-parse-yapp.ncl") pkgs
  & (import "perl-class-inspector.ncl") pkgs
  & (import "perl-file-sharedir-install.ncl") pkgs
  & (import "perl-file-sharedir.ncl") pkgs
  & (import "perl-xml-parser.ncl") pkgs
