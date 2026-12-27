{
  lib-licenses,
  lib-platforms,
  mkDerivation,
  attr-rename',
  attr-omit-null,
}:
name:
{
  version,
  src ? null,
  description ? "",
  homepage ? "",
  license ? lib-licenses.gpl3Plus,
  platforms ? lib-platforms.unix,
  flags ? {
    configure = null;
    cmake = null;
    meson = null;
    make = null;
    build = null;
    install = null;
  },
  phase ? {
    patch = null;
    patch-pre = null;
    patch-post = null;
    install = null;
    install-pre = null;
    install-post = null;
    build = null;
    build-pre = null;
    build-post = null;
    check = null;
    check-pre = null;
    check-post = null;
    configure = null;
    configure-pre = null;
    configure-post = null;
    unpack = null;
    unpack-pre = null;
    unpack-post = null;
    fixup = null;
    fixup-pre = null;
    fixup-post = null;
  },
  deps ? {
    propagated = [ ];
    propagated-native = [ ];
    native = [ ];
    build = [ ];
    check = [ ];
  },
  dont ? {
    unpack = null;
    patch = null;
    configure = null;
    build = null;
    install = null;
    fixup = null;
    check = null;
  },
  env ? { },
  ...
}@base-args:
let
  rest = removeAttrs base-args [
    "version"
    "description"
    "homepage"
    "license"
    "platforms"
    "env"
    "outputs"
    "strict-deps"
    "passthru"
    "check"
    "flags"
    "phase"
    "deps"
    "dont"
    "meta"
    "src"
    "desktop-items"
  ];
  args = {
    inherit version env;
    pname = name;
    meta = {
      description = description;
      homepage = homepage;
      license = license;
      platforms = platforms;
    };
  };
  rest-args =
    (attr-omit-null { inherit src; })
    // (attr-rename' {
      desktopItems = "desktop-items";
      doCheck = "check";
      mainProgram = "main-program";
    } base-args)
    // (attr-rename' {
      unpackPhase = "unpack";
      preUnpack = "unpack-pre";
      postUnpack = "unpack-post";
      patchPhase = "patch";
      prePatch = "patch-pre";
      postPatch = "patch-post";
      configurePhase = "configure";
      preConfigure = "configure-pre";
      postConfigure = "configure-post";
      buildPhase = "build";
      preBuild = "build-pre";
      postBuild = "build-post";
      checkPhase = "check";
      preCheck = "check-pre";
      postCheck = "check-post";
      installPhase = "install";
      preInstall = "install-pre";
      postInstall = "install-post";
      fixupPhase = "fixup";
      preFixup = "fixup-pre";
      postFixup = "fixup-post";
    } phase)
    // (attr-rename' {
      configureFlags = "configure";
      cmakeFlags = "cmake";
      mesonFlags = "meson";
      makeFlags = "make";
      buildFlags = "build";
      installFlags = "install";
    } flags)
    // (attr-rename' {
      nativeCheckInputs = "check";
      propagatedNativeBuildInputs = "propagated-native";
      propagatedBuildInputs = "propagated";
      nativeBuildInputs = "native";
      buildInputs = "build";
    } deps)
    // (attr-rename' {
      dontUnpack = "unpack";
      dontPatch = "patch";
      dontConfigure = "configure";
      dontBuild = "build";
      dontInstall = "install";
      dontFixup = "fixup";
      dontCheck = "check";
    } dont);
in
mkDerivation (args // rest-args // rest)
