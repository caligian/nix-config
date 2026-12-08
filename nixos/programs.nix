{
  user,
  lib,
  pkgs,
  config,
  ...
}:
let
  importProgram =
    name:
    import "/etc/nixos/programs/${name}.nix" {
      inherit
        user
        lib
        pkgs
        config
        ;
    };
  require =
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
          start = "/run/current-system/sw/bin/ryzen-boost-start";
          end = "/run/current-system/sw/bin/ryzen-boost-end";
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
      capSysNice = true;
    };
    steam = {
      gamescopeSession.enable = true;
    };
  } // (require ["tmux" "nix-ld" "dconf"]);
}
