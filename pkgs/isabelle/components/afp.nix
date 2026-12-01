{ pkgs, stdenv, stdenvNoCC, lib, isabelle }:

stdenvNoCC.mkDerivation rec {
  pname = "AFP";
  version = "2026";

  src = pkgs.fetchhg {
    url = "https://foss.heptapod.net/isa-afp/afp-2026";
    rev = "f6e416b4529150bcbb01bf3b9e70135a235525a3";
    sha256 = "sha256-4Nbp1D7+SIFQTFMWDrnAr12IGwfAuYlt0wBjoaAvCKc=";
  };

  dontConfigure = true;
  dontBuild = true;

  # Registration is done by isabelle.withComponents.
  installPhase = ''
    runHook preInstall

    dir=$out/${import ../contrib-dir.nix { inherit stdenv isabelle; }}/${pname}-${version}
    mkdir -p $dir
    cp -r thys/* $dir/
    rm -rf $dir/Go/test

    runHook postInstall
  '';

  meta = with lib; {
    description = "Archive of Formal Proofs";
    homepage = "https://isa-afp.org";
  };
}
