{
  pkgs,
  utils,
  ...
}:
let
  importprograms = utils.importprograms;
in
{
  programs = {
    fzf = {
      keybindings = true;
      fuzzyCompletion = true;
    };
    gpaste.enable = true;
    firefox.enable = true;
    appimage.enable = true;
    nm-applet.enable = false;
    direnv = {
      enable = false;
      nix-direnv.enable = true;
    };
    gamescope = {
      enable = true;
      capSysNice = true;
    };
    steam = {
      gamescopeSession.enable = true;
      extraCompatPackages = with pkgs; [
        proton-ge-bin
      ];
    };
  }
  // importprograms [
    "tmux"
    "nix-ld"
    "dconf"
    "bash"
    "gamemode"
  ];
}
