{
  utils,
  pkgs,
  ...
}:
utils.make-service "${pkgs.mako}/bin/mako" {
  Description = "Mako notification daemon";
  PartOf = [ "graphical-session.target" ];
  After = [ "graphical-session.target" ];
  ConditionEnvironment = "XDG_CURRENT_DESKTOP=sway";
  Restart = "on-failure";
  Wants = [ "graphical-session.target" ];
}
