# wheel -- the reference wheel-building tool / bdist_wheel backend. flit_core
# backend. Build-only module.
fun pkgs =>
  let python_wheel_src = {
    nvchecker = {
      source = "pypi",
      pypi = "wheel",
    },
    version | default = "0.48.0",
    name = "python-wheel-src-%{version}",
    tag = "Source",
    object_hash | default = "94800765601e9171bf5d58d066e640662842bcedcbab982b2c90787a2c987322",
    origin = {
      tag = "Http",
      url = "https://files.pythonhosted.org/packages/source/w/wheel/wheel-%{version}.tar.gz",
    },
  }
  in

  let python_wheel = {
    name = "python-wheel-%{inputs.source.version}",
    tag = "PythonModule",
    deps = {
      build = [
        pkgs.python_flit_core,
      ],
      runtime = [
        pkgs.python,
      ],
    },
    config = {},
    inputs = {
      source = pkgs.python_wheel_src,
    },
  }
  in

  { include [python_wheel_src, python_wheel] }
