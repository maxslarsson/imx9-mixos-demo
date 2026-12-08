inputs:
inputs.nixpkgs.lib.genAttrs
  [
    "aarch64-darwin"
    "aarch64-linux"
    "x86_64-linux"
  ]
  (
    system:
    import inputs.nixpkgs {
      inherit system;
      config.allowUnfree = true;
      overlays = [
        inputs.mixos.overlays.default
        inputs.self.overlays.default
      ];
    }
  )
