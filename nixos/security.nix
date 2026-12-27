{ pkgs, ... }:
let
  systemctl-bin = "/run/current-system/sw/bin/systemctl";
in
{
  security = {
    sudo = {
      enable = true;
      extraConfig = ''
        Defaults timestamp_timeout=15
        Defaults env_keep += "NIX_PATH"
      '';
      extraRules = [
        {
          groups = [ "wheel" ];
          commands = [
            {
              command = "${systemctl-bin} start ryzenadj-loop.service";
              options = [ "NOPASSWD" ];
            }
            {
              command = "${systemctl-bin} stop ryzenadj-loop.service";
              options = [ "NOPASSWD" ];
            }
          ];
        }
        {
          users = [ "Kerambit" ];
          commands = [
            {
              command = "${pkgs.ryzenadj}/bin/ryzenadj";
              options = [ "NOPASSWD" ];
            }
          ];
        }
      ];
    };
    polkit.enable = true;
    pam.services.gdm.enableGnomeKeyring = true;
  };
}
