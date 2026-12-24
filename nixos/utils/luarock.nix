{
  buildLuaPackage,
  fetch-github,
  fetch-url,
  buildLuarocksPackage,
  is-null,
  attr-rename,
  attr-omit-null,
}:
name:
{
  version,
  owner,
  repo,
  commit,
  hash,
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
  submodules ? true,
  build ? true,
}:
if is-null rockspec then
  buildLuaPackage (
    {
      pname = name;
      version = version;
      src = fetch-github owner repo {
        inherit
          commit
          hash
          submodules
          ;
      };
      nativeBuildInputs = deps.native;
      buildInputs = deps.build;
      propagatedBuildInputs = deps.propagated;
      dontBuild = !build;
    }
    // attr-omit-null (
      attr-rename {
        installPhase = "install";
        patchPhase = "patch";
        postFixup = "fixup-post";
        preFixup = "fixup-pre";
      } phase
    )
  )
else if
  builtins.any (x: !(is-null x)) [
    phase.install
    phase.patch
    phase.fixup-pre
    phase.fixup-post
  ]
then
  throw "make-luarock: install/patch/pre cannot be used with rockspec (got '${name}')"
else
  let
    rockUrl = rockspec.url or "mirror://luarocks/${name}-${version}.rockspec";
    rockHash = rockspec.hash;
  in
  buildLuarocksPackage (
    {
      pname = name;
      version = version;
      src = fetch-github owner repo {
        inherit
          commit
          hash
          submodules
          ;
      };
      knownRockspec = (fetch-url rockUrl rockHash).outPath;
      nativeBuildInputs = deps.native;
      buildInputs = deps.build;
      propagatedBuildInputs = deps.propagated;
    }
    // attr-omit-null (attr-rename { postFixup = "fixup-post"; } phase)
  )
