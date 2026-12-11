{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  buildPackages,
  perl,
}:
let
  config = "dart-mx95";
in
# NXP's System Manager, which serves clocks, power and pins to Linux over SCMI.
stdenvNoCC.mkDerivation {
  pname = "imx-sm";
  version = "2026q2-unstable-2026-08-03";

  src = fetchFromGitHub {
    owner = "varigit";
    repo = "imx-sm";
    rev = "d64248f0d565f313551f35f6cfafbc051eefa72c";
    hash = "sha256-tyd9/F5MwzXCThcyi7s2q9MLGcjlEAf25d73qT4VP8Y=";
  };

  postPatch = ''
    patchShebangs configs
    substituteInPlace sm/makefiles/build_info.mak --replace-fail /bin/echo echo
  '';

  nativeBuildInputs = [
    buildPackages.gcc-arm-embedded
    perl
  ];

  # meta-imx's flags; `make cfg` generates the config first.
  makeFlags = [
    "CONFIG=${config}"
    "SM_CROSS_COMPILE=arm-none-eabi-"
    "M=2"
  ];
  enableParallelBuilding = true;
  preBuild = ''
    make CONFIG=${config} cfg
  '';

  installPhase = ''
    runHook preInstall
    install -Dm0644 -t $out build/${config}/m33_image.bin
    runHook postInstall
  '';

  allowedReferences = [ ];

  meta.license = lib.licenses.bsd3;
}
