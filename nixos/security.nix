{ pkgs, ... }: {
  security = {
    sudo = {
      enable = true;
      extraConfig = ''
        Defaults timestamp_timeout=15
        Defaults env_keep += "NIX_PATH"
      '';
      extraRules = [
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
