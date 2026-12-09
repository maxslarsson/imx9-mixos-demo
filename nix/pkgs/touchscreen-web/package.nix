{ lib, buildNpmPackage }:
let
  root = ../../../touchscreen-web;
in
# Static files served from file://, so one output fits every platform.
buildNpmPackage {
  pname = "touchscreen-web";
  version = "0.1.0";

  src = lib.fileset.toSource {
    inherit root;
    fileset = lib.fileset.unions [
      (root + "/package.json")
      (root + "/package-lock.json")
      (root + "/index.html")
      (root + "/tsconfig.json")
      (root + "/vite.config.ts")
      (root + "/src")
    ];
  };

  npmDepsHash = "sha256-6MD98f6JUjmtxg42yhGqUrRwHXcqYXmvym6S6QpW8Rk=";

  installPhase = ''
    runHook preInstall
    cp -r dist $out
    runHook postInstall
  '';
  allowedReferences = [ ];

  meta.platforms = lib.platforms.all;
}
