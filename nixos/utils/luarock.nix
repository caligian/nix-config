{
  buildLuaPackage,
  fetch,
  when,
  buildLuarocksPackage,
}:
name:
{
  version,
  owner,
  repo,
  commit,
  hash,
  rockspec ? null,
  requires ? [ ],
  deps ? [ ],
  propagate ? [ ],
  pre ? null,
  post ? null,
  install ? null,
  patch ? null,
  submodules ? true,
  build ? true,
}:
if isNull rockspec then
  buildLuaPackage (
    {
      pname = name;
      version = version;
      src = fetch.github owner repo {
        inherit
          commit
          hash
          submodules
          ;
      };
      nativeBuildInputs = requires;
      buildInputs = deps;
      propagatedBuildInputs = propagate;
      dontBuild = !build;
    }
    // when.exists {
      installPhase = install;
      patchPhase = patch;
      postFixup = post;
      preFixup = pre;
    }
  )
else if
  builtins.any (x: !(isNull x)) [
    install
    patch
    pre
  ]
then
  throw "make.luarock: install/patch/pre cannot be used with rockspec (got '${name}')"
else
  let
    rockUrl = rockspec.url or "mirror://luarocks/${name}-${version}.rockspec";
    rockHash = rockspec.hash;
  in
  buildLuarocksPackage (
    {
      pname = name;
      version = version;
      src = fetch.github owner repo {
        inherit
          commit
          hash
          submodules
          ;
      };
      knownRockspec = (fetch.url rockUrl rockHash).outPath;
      nativeBuildInputs = requires;
      buildInputs = deps;
      propagatedBuildInputs = propagate;
    }
    // when.exists { postFixup = post; }
  )
