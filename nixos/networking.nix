{ user, ... }: {
  networking = {
    hostName = user;
    networkmanager = {
      enable = true;
      wifi = {
        powersave = false;
        # backend = "iwd";
      };
    };
    wireless = {
      enable = true;
      # iwd = {
      #   settings = {
      #     General.EnableNetworkConfiguration = false;
      #     DriverQuirks.PowerSaveDisable = true;
      #   };
      # };
    };
    nameservers = [
      "1.1.1.1"
      "1.0.0.1"
    ];
  };
}
