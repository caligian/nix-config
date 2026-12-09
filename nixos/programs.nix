{
  user,
  lib,
  pkgs,
  config,
  ...
}:
let
  utils = import /etc/nixos/utils.nix { inherit user pkgs lib; };
  importProgram =
    name:
    import /etc/nixos/programs/${name}.nix {
      inherit
        utils
        lib
        pkgs
        config
        ;
    };
  importPrograms =
    names:
    builtins.listToAttrs (
      map (name: {
        name = name;
        value = importProgram name;
      }) names
    );
in
{
  programs = {
    ssh = {
      startAgent = false;
    };
    gamemode = {
      enable = true;
      enableRenice = true;
      settings = {
        general = {
          renice = 10;
        };
        custom = {
          start = "${pkgs.power-profiles-daemon}/bin/powerprofilesctl set performance";
          end = "${pkgs.power-profiles-daemon}/bin/powerprofilesctl set balanced";
        };
      };
    };
    steam.enable = false;
    gpaste.enable = true;
    firefox.enable = true;
    chromium.enable = true;
    appimage.enable = true;
    nm-applet.enable = true;
    direnv = {
      enable = false;
      nix-direnv.enable = true;
    };
    gamescope = {
      enable = true;
      capSysNice = false;
    };
    steam = {
      gamescopeSession.enable = true;
    };
  }
  // (importPrograms [
    "tmux"
    "nix-ld"
    "dconf"
  ]);
}
