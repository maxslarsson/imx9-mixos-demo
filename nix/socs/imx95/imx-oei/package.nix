{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  buildPackages,
}:
# The Cortex-M33 image that trains the DDR before SPL.
stdenvNoCC.mkDerivation {
  pname = "imx-oei";
  version = "0-unstable-2026-10-29";

  src = fetchFromGitHub {
    owner = "varigit";
    repo = "imx-oei";
    rev = "539ab0759cdf8aa658d26ccb095333a87a0ab925";
    hash = "sha256-XI/oU+SlLkz0Wa63qiN17pSIwHExiun+Gf2+OnPlnQk=";
  };

  postPatch = ''
    substituteInPlace oei/makefiles/build_info.mak --replace-fail /bin/echo echo
  '';

  nativeBuildInputs = [ buildPackages.gcc-arm-embedded ];

  # Variscite's flags plus meta-imx's r=B0.
  makeFlags = [
    "board=mx95-var-dart"
    "oei=ddr"
    "r=B0"
    # The 8 GB module; 4 GB and 16 GB use lpddr5_4gb_* and lpddr5_16gb_*.
    "DDR_CONFIG=lpddr5_8gb_6400mbps_train_timing"
    "DEBUG=1"
    "OEI_CROSS_COMPILE=arm-none-eabi-"
  ];
  enableParallelBuilding = true;

  installPhase = ''
    runHook preInstall
    install -Dm0644 -t $out build/mx95-var-dart/ddr/oei-m33-ddr.bin
    runHook postInstall
  '';

  allowedReferences = [ ];

  meta.license = lib.licenses.bsd3;
}
