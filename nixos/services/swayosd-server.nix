{
  utils,
  pkgs,
  ...
}:
utils.make-service "${pkgs.swayosd}/bin/swayosd-server" {
  Description = "SwayOSD server";
  PartOf = [ "graphical-session.target" ];
  After = [ "graphical-session.target" ];
  ConditionEnvironment = "XDG_CURRENT_DESKTOP=sway";
  Restart = "on-failure";
  Wants = [ "graphical-session.target" ];
}
