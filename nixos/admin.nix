{
  pkgs,
  lib,
  user,
  ...
}:
let
  env = import /etc/nixos/env.nix { inherit pkgs lib user; };
  path = import /etc/nixos/paths.nix { inherit user env; };
in
{
  inherit env path;
}

