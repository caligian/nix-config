{
  mkDerivation,
  fetch,
  lib,
  when,
}:
name:
{
  version,
  owner,
  repo,
  commit,
  hash,
  submodules ? true,
  requires ? [ ],
  deps ? [ ],
  build ? true,
  patch ? null,
  install ? null,
  pre ? null,
  post ? null,
  desc ? "",
  homepage ? "",
  license ? lib.licenses.gpl3Plus,
  platforms ? lib.platforms.unix,
  propagate ? [ ],
}:
mkDerivation (
  {
    pname = name;
    version = version;
    src = fetch.github owner repo {
      inherit commit submodules hash;
    };
    propagatedBuildInputs = propagate;
    nativeBuildInputs = requires;
    buildInputs = deps;
    dontBuild = !build;
    meta = {
      description = desc;
      homepage = homepage;
      license = license;
      platforms = platforms;
    };
  }
  // when.exists {
    patchPhase = patch;
    installPhase = install;
    preFixup = pre;
    postFixup = post;
  }
)
