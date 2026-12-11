{
  lib,
  stdenvNoCC,
  fetchurl,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "firmware-ele-imx";
  version = "2.0.7";

  src = fetchurl {
    url = "https://www.nxp.com/lgfiles/NMG/MAD/YOCTO/firmware-ele-imx-${finalAttrs.version}-0265375.bin";
    hash = "sha256-ok8Oa+eDoJKB1EsML7Ju1xkDg4dEHn7zJbnUxRRZKx0=";
  };

  # Building this accepts NXP's EULA on the operator's behalf.
  unpackCmd = "sh $curSrc --auto-accept --force";

  # EdgeLock Enclave firmware for i.MX93 A1 and i.MX95 B0, first in flash.bin.
  installPhase = ''
    runHook preInstall
    install -Dm0644 -t $out mx93a1-ahab-container.img mx95b0-ahab-container.img
    runHook postInstall
  '';

  allowedReferences = [ ];

  meta.license = lib.licenses.unfree;
})
