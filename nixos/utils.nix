{
  pkgs,
  lib,
  ...
}:
let
  mkGnomeKeymap =
    index: name: spec:
    let
      keys = builtins.elemAt spec 0;
      run = builtins.elemAt spec 1;
      isScriptPath = p: lib.hasPrefix "/" (toString p) && builtins.pathExists (toString p);
      command =
        if isScriptPath run then
          toString (pkgs.writeShellScript "gnome-kb-${toString index}" (builtins.readFile run))
        else
          run;
    in
    {
      name = "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom${toString index}";
      value = {
        inherit name;
        binding = keys;
        inherit command;
      };
    };
  mkGnomeKeymaps =
    specs:
    let
      names = lib.attrNames specs;
      entries = map (
        i:
        let
          name = builtins.elemAt names i;
          entry = mkGnomeKeymap i name specs.${name};
        in
        entry
      ) (builtins.genList (i: i) (builtins.length names));
    in
    (builtins.listToAttrs entries)
    // {
      "org/gnome/settings-daemon/plugins/media-keys".custom-keybindings = builtins.genList (
        i: "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom${toString i}/"
      ) (builtins.length names);
    };
  safeReadFileType =
    src:
    let
      result = builtins.tryEval (builtins.readFileType src);
    in
    if result.success then result.value else null;
  isFileType =
    src: type:
    let
      result = safeReadFileType src;
    in
    if !(isNull result) then result == type else false;
  isPath = src: !(isNull (safeReadFileType src));
  isFile = src: isFileType src "regular";
  isDir = src: isFileType src "directory";
  isSymlink = src: isFileType src "symlink";
  gsub =
    src: replacements:
    let
      varnames = map (name: "%${name}%") builtins.attrNames replacements;
      values = map toString (builtins.attrValues replacements);
      text = if isFile src then builtins.readFile src else toString src;
    in
    lib.replaceStrings varnames values text;
  mkAppOverlay =
    overlayName: interpreter: scriptName:
    { ... }@args:
    final: prev:
    let
      appArgs = {
        name = overlayName;
        text = ''
          exec ${lib.getExe prev.${interpreter}} /etc/nixos/include/${scriptName} "$@"
        '';
      }
      // args;
    in
    {
      ${overlayName} = pkgs.writeShellApplication appArgs;
    };
  mkAppOverlays =
    specs:
    lib.composeManyExtensions (
      lib.mapAttrsToList (
        overlayName: spec:
        let
          argsLen = builtins.length spec;
        in
        if argsLen < 2 || argsLen > 3 then
          throw "mkAppOverlays: expected [interpreter scriptName (optionalAttrs)], got list of length ${toString argsLen}"
        else
          mkAppOverlay overlayName (builtins.elemAt spec 0) (builtins.elemAt spec 1) (
            if argsLen == 3 then builtins.elemAt spec 2 else { }
          )
      ) specs
    );
  mkScriptOverlay = overlayName: interpreter: scriptName: final: prev: {
    ${overlayName} = prev.writeShellScriptBin overlayName ''
      exec ${lib.getExe prev.${interpreter}} /etc/nixos/include/${scriptName} "$@"
    '';
  };
  mkScriptOverlays =
    specs:
    lib.composeManyExtensions (
      lib.mapAttrsToList (
        overlayName: spec:
        if builtins.length spec != 2 then
          throw "mkScriptOverlays: expected [interpreter scriptName], got list of length ${toString (builtins.length spec)}"
        else
          mkScriptOverlay overlayName (builtins.elemAt spec 0) (builtins.elemAt spec 1)
      ) specs
    );
in
{
  keys = builtins.attrNames;
  values = builtins.attrValues;
  get = builtins.getAttr;
  has = builtins.hasAttr;
  at = builtins.elemAt;
  slurp = builtins.readFile;
  reduce = builtins.foldl';
  amap = builtins.mapAttrs;

  inherit mkGnomeKeymap mkGnomeKeymaps;
  inherit gsub;
  inherit mkScriptOverlay mkScriptOverlays;
  inherit mkAppOverlay mkAppOverlays;
  inherit
    isFile
    isDir
    isSymlink
    isFileType
    isPath
    ;
}
