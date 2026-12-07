{
  lib,
  pkgs,
  ...
}:
let
  setGnomeKeymaps =
    specs:
    let
      isScriptPath =
        p:
        let
          s = toString p;
        in
        lib.hasPrefix "/" s && builtins.pathExists s;
      mkPath = i: "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom${toString i}/";
      mkEntry =
        i: spec:
        let
          cmd =
            if isScriptPath spec.run then
              toString (pkgs.writeShellScript "gnome-kb-${toString i}" (builtins.readFile spec.run))
            else
              spec.run;
        in
        {
          name = "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom${toString i}";
          value = {
            inherit (spec) name;
            binding = spec.keys;
            command = cmd;
          };
        };
    in
    builtins.listToAttrs (lib.imap0 mkEntry specs)
    // {
      "org/gnome/settings-daemon/plugins/media-keys".custom-keybindings = builtins.genList mkPath (
        builtins.length specs
      );
    };
in
  setGnomeKeymaps

