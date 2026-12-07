{
  lib,
  ...
}:
interpreter: overlayName: scriptName: final: prev: {
  ${overlayName} = prev.writeShellScriptBin overlayName ''
    exec ${lib.getExe prev.${interpreter}} /etc/nixos/include/${scriptName} "$@"
  '';
}
