{
  attr-rm,
  attr-rename',
  attr-merge,
  fetchurl,
  fetchgit,
  fetchFromGitHub,
  gitConfigFile,
  fakeHash,
  fetchPypi,
}:
let
  fetch-pypi =
    name: version:
    {
      hash ? fakeHash,
    }:
    fetchPypi {
      pname = name;
      inherit version hash;
    };
  fetch-url =
    url: hash:
    fetchurl {
      inherit url hash;
    };
  fetch-git =
    url: commit:
    {
      deps ? {
        native = [ ];
      },
      phase ? {
        netrc = null;
        checkout-post = "";
        fetch-pre = "";
        fetch-post = "";
      },
      dst ? "",
      git-config-file ? gitConfigFile,
      submodules ? true,
      deep-clone ? false,
      passthru ? { },
      meta ? { },
      ...
    }@specs:
    let
      normalized-keys = [
        "deps"
        "phase"
        "submodules"
        "deep-clone"
        "git-config-file"
        "dst"
        "branch"
        "derivation-args"
      ];
      rest-args = attr-rm normalized-keys specs;
      args = attr-merge [
        {
          inherit url passthru meta;
          rev = commit;
          rootDir = dst;
          gitConfigFile = git-config-file;
          fetchSubmodules = submodules;
          deepClone = deep-clone;
          postCheckout = phase.checkout-post;
          nativeBuildInputs = deps.native;
          preFetch = phase.fetch-pre;
        }
        (attr-rename' {
          netrcPhase = "netrc";
        } phase)
        (attr-rename' {
          branchName = "branch";
          derivationArgs = "derivation-args";
        } specs)
        rest-args
      ];
    in
    fetchgit args;
  fetch-github =
    owner: repo:
    {
      commit,
      hash,
      submodules ? true,
      meta ? { },
      ...
    }@rest:
    fetchFromGitHub (
      {
        inherit
          owner
          repo
          hash
          meta
          ;
        rev = commit;
        fetchSubmodules = submodules;
      }
      // (attr-rm [
        "commit"
        "hash"
        "submodules"
      ] rest)
    );
in
{
  inherit
    fetch-git
    fetch-github
    fetch-url
    fetch-pypi
    ;
}
