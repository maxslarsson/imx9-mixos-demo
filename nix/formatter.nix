inputs: inputs.nixpkgs.lib.mapAttrs (_: pkgs: pkgs.nixfmt-tree) inputs.self.legacyPackages
