{
  attr-rm,
  attr-rename',
  fetch-pypi,
  fetch-github,
  fakeHash,
  buildPythonPackage,
}:
let
  # Python utils;
  make-python-pkg =
    name:
    {
      version,
      pyproject,
      src,
      build-system,
      check ? false,
      ...
    }@rest-args:
    let
      other-args = attr-rm [ "version" "pyproject" "src" "build-system" "check" ] rest-args;
    in
    buildPythonPackage (
      {
        pname = name;
        doCheck = check;
        inherit
          version
          pyproject
          build-system
          src
          ;
      }
      // other-args
    );
  make-python-github-pkg =
    name:
    {
      version,
      owner,
      repo,
      commit,
      pyproject,
      build-system,
      check ? false,
      submodules ? true,
      branch ? null,
      hash ? fakeHash,
      ...
    }@rest-args:
    let
      other-args = attr-rm [
        "version"
        "owner"
        "repo"
        "commit"
        "hash"
        "pyproject"
        "build-system"
        "check"
        "submodules"
        "branch"
      ] rest-args;
    in
    make-python-pkg name (
      {
        src = fetch-github owner repo {
          inherit
            commit
            hash
            submodules
            branch
            ;
        };
        inherit
          version
          pyproject
          build-system
          check
          ;
      }
      // other-args
    );
  make-python-pypi-pkg =
    name: version:
    {
      pyproject,
      hash ? fakeHash,
      build-system,
      check ? false,
      ...
    }@rest-args:
    let
      other-args = attr-rm [ "pyproject" "hash" "build-system" "check" "deps" ] rest-args;
    in
    make-python-pkg name (
      {
        src = fetch-pypi name version { inherit hash; };
        inherit
          version
          pyproject
          build-system
          check
          ;
      }
      // other-args
      // (attr-rename' { dependencies = "deps"; } rest-args)
    );

in
{
  inherit
    make-python-pkg
    make-python-pypi-pkg
    make-python-github-pkg
    ;
}
