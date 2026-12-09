{
  isString,
  composeManyExtensions,
  mapAttrsToList,
  elemAt,
  length,
  typeOf,
  isFile,
}:
let
  assertExists =
    script:
    let
      path = /etc/nixos/include/${script};
    in
    if !(isFile path) then throw "overlay.*: Script does not exist at ${path}" else true;
  mkAppOverlay =
    overlayName: interpreter: scriptName:
    { ... }@args:
    if !(assertExists scriptName) || !(isString scriptName) then
      throw "make.overlay.app: scriptName must be a string, got a ${typeOf scriptName}"
    else
      final: prev:
      let
        appArgs = {
          name = overlayName;
          text = ''
            exec ${interpreter} /etc/nixos/include/${scriptName} "$@"
          '';
        }
        // args;
      in
      {
        ${overlayName} = prev.writeShellApplication appArgs;
      };
  mkAppOverlays =
    specs:
    composeManyExtensions (
      mapAttrsToList (
        overlayName: spec:
        let
          argsLen = length spec;
        in
        if argsLen < 2 || argsLen > 3 then
          throw "mkAppOverlays: expected [interpreter scriptName (optionalAttrs)], got list of length ${toString argsLen}"
        else
          mkAppOverlay overlayName (elemAt spec 0) (elemAt spec 1) (
            if argsLen == 3 then elemAt spec 2 else { }
          )
      ) specs
    );
  mkScriptOverlay =
    overlayName: interpreter: scriptName:
    if !(assertExists scriptName) || !(isString scriptName) then
      throw "make.overlay.script: scriptName must be a string, got a ${typeOf scriptName}"
    else
      final: prev: {
        ${overlayName} = prev.writeShellScriptBin overlayName ''
          exec ${interpreter} /etc/nixos/include/${scriptName} "$@"
        '';
      };
  mkScriptOverlays =
    specs:
    composeManyExtensions (
      mapAttrsToList (
        overlayName: spec:
        if length spec != 2 then
          throw "mkScriptOverlays: expected [interpreter scriptName], got list of length ${toString (length spec)}"
        else
          mkScriptOverlay overlayName (elemAt spec 0) (elemAt spec 1)
      ) specs
    );
in
{
  script = mkScriptOverlay;
  scripts = mkScriptOverlays;
  app = mkAppOverlay;
  apps = mkAppOverlays;
}
