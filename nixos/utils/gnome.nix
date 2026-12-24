{
  elemAt,
  isPath,
  readFile,
  length,
  genList,
  writeShellScript,
  attrNames,
  listToAttrs,
}:
let
  keymap =
    index: name: spec:
    let
      keys = elemAt spec 0;
      run = elemAt spec 1;
      command =
        if isPath run then toString (writeShellScript "gnome-kb-${toString index}" (readFile run)) else run;
    in
    {
      name = "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom${toString index}";
      value = {
        inherit name;
        binding = keys;
        inherit command;
      };
    };
  keymaps =
    specs:
    let
      names = attrNames specs;
      entries = map (
        i:
        let
          name = elemAt names i;
          entry = keymap i name specs.${name};
        in
        entry
      ) (genList (i: i) (length names));
    in
    (listToAttrs entries)
    // {
      "org/gnome/settings-daemon/plugins/media-keys".custom-keybindings = genList (
        i: "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom${toString i}/"
      ) (length names);
    };
in
{
  make-gnome-keymap = keymap;
  make-gnome-keymaps = keymaps;
}
