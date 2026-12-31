{ flake, root, ... }:
let
  hostname = "alpha";
  username = "zacharie";

  host = flake.nixosConfigurations.${hostname};
  inherit (host) pkgs lib;
  internalLib = (import (root + "/lib.nix") pkgs lib).mkLib pkgs;

  userEval = lib.evalModules {
    specialArgs = flake.inputs // {
      inherit (flake) inputs;
      inherit pkgs hostname username;
      systemConfig = host.config;
      hmConfig = host.config.home-manager.users.${username};
      lib = internalLib;
    };
    modules = [
      {
        options = {
          system = lib.mkOption {
            inherit (host) type;
            default = { };
          };

          hm = lib.mkOption {
            type = host.options.home-manager.users.type.nestedTypes.elemType;
            default = { };
          };

          user = lib.mkOption {
            type = host.options.users.users.type.nestedTypes.elemType;
            default = { };
          };
        };
      }
    ] ++ [
      (root + "/hosts/${hostname}")
      (root + "/users/${username}")
      (root + "/users/${username}/hosts/${hostname}.nix")
    ]
    ++ internalLib.import (root + "/options");
  };
in
lib.genAttrs [ "hosts" "users" "config" "options" ] (_: userEval)
  // {
  "hosts/${hostname}/hardware.nix" = host;
}
