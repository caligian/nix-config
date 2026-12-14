{
  pkgs,
  lib,
  user,
  ...
}:
let
  env = import /etc/nixos/env.nix { inherit pkgs lib user; };
  paths = import /etc/nixos/paths.nix { inherit user env; };
in
{
  user = user;
  path = paths;
  file = paths.file;
  dir = paths.dir;
  env = env;
}
