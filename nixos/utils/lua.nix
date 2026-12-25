{
  buildLuarocksPackage,
  buildLuaPackage,
  fetch-github,
  fetch-url,
  is-null,
  attr-rename',
}:
let
  make-lua-github-pkg =
    name:
    {
      version,
      owner,
      repo,
      commit,
      hash,
      submodules,
      branch ? null,
      ...

    }@base-args:
    let
      rest-args = attr-rename' [
        "branch"
        "submodules"
        "version"
        "owner"
        "repo"
        "commit"
        "hash"
      ] base-args;
      src = fetch-github owner repo {
        inherit
          commit
          hash
          submodules
          branch
          ;
      };
    in
    make-lua-pkg (
      {
        inherit src version;
      }
      // rest-args
    );
  make-lua-pkg =
    name:
    {
      version,
      src,
      rockspec ? null,
      deps ? {
        native = [ ];
        propagated = [ ];
        build = [ ];
      },
      phase ? {
        install = null;
        patch = null;
        fixup = null;
        fixup-pre = null;
        fixup-post = null;
      },
      build ? true,
    }:
    if is-null rockspec then
      buildLuaPackage (
        {
          pname = name;
          version = version;
          src = src;
          nativeBuildInputs = deps.native;
          buildInputs = deps.build;
          propagatedBuildInputs = deps.propagated;
          dontBuild = !build;
        }
        // (attr-rename' {
          installPhase = "install";
          patchPhase = "patch";
          postFixup = "fixup-post";
          preFixup = "fixup-pre";
        } phase)
      )
    else
      let
        rockUrl = rockspec.url or "mirror://luarocks/${name}-${version}.rockspec";
        rockHash = rockspec.hash;
      in
      buildLuarocksPackage (
        {
          pname = name;
          version = version;
          src = src;
          knownRockspec = (fetch-url rockUrl rockHash).outPath;
          nativeBuildInputs = deps.native;
          buildInputs = deps.build;
          propagatedBuildInputs = deps.propagated;
        }
        // (attr-rename' { postFixup = "fixup-post"; } phase)
      );
in
{
  inherit make-lua-pkg make-lua-github-pkg;
}
