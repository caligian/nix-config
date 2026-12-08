{
  user,
  ...
}:
let
  paths = import /etc/nixos/paths.nix { inherit user; };
  env = import /etc/nixos/env.nix { inherit user; };
in
{
  path = paths;
  env = env;
}
