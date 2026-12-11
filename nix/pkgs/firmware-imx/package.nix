{
  lib,
  stdenvNoCC,
  fetchurl,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "firmware-imx";
  version = "8.33";

  src = fetchurl {
    url = "https://www.nxp.com/lgfiles/NMG/MAD/YOCTO/firmware-imx-${finalAttrs.version}-7ce4783.bin";
    hash = "sha256-KyS4wFm0wRA0QSBjW8Kx3hspY/iU2e3ZFnBO6c8bWLg=";
  };

  # Building this accepts NXP's EULA on the operator's behalf.
  unpackCmd = "sh $curSrc --auto-accept --force";

  # DDR training firmware for flash.bin, LPDDR4 for the i.MX93 and LPDDR5 for the i.MX95.
  installPhase = ''
    runHook preInstall
    install -Dm0644 -t $out firmware/ddr/synopsys/lpddr4_{i,d}mem_{1,2}d_v202201.bin
    install -Dm0644 -t $out firmware/ddr/synopsys/lpddr5_{i,d}mem{,_qb}_v202409.bin
    runHook postInstall
  '';

  allowedReferences = [ ];

  meta.license = lib.licenses.unfree;
})
