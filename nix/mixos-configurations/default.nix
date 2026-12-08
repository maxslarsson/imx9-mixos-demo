inputs:
let
  inherit (inputs.nixpkgs.lib) mapAttrs mkDefault filterAttrs;
in
# One MixOS system per folder.
mapAttrs (
  name: _:
  inputs.mixos.lib.mixosSystem {
    modules = [
      (
        { pkgs, ... }:
        {
          _module.args.inputs = inputs;
          etc."hostname".source = mkDefault (pkgs.writeText "hostname" name);
        }
      )
      ./${name}/default.nix
    ];
  }
) (filterAttrs (_: type: type == "directory") (builtins.readDir ./.))
