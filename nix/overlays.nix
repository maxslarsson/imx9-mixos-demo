_:
let
  # The shared ./pkgs plus the SoC's own ./socs/<soc>.
  mkScope =
    final: soc:
    final.lib.recurseIntoAttrs (
      final.makeScopeWithSplicing' {
        otherSplices = final.generateSplicesForMkScope soc;
        f =
          self:
          final.lib.packagesFromDirectoryRecursive {
            inherit (self) callPackage;
            directory = ./pkgs;
          }
          // final.lib.packagesFromDirectoryRecursive {
            inherit (self) callPackage;
            directory = ./socs/${soc};
          };
      }
    );
in
{
  default = final: _: {
    imx93 = mkScope final "imx93";
    imx95 = mkScope final "imx95";
  };
}
