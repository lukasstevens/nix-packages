{ lib, stdenv, stdenvNoCC, fetchFromGitHub, isabelle }:

stdenvNoCC.mkDerivation rec {
  pname = "pide-ai";
  version = "2026-6618654";

  src = fetchFromGitHub {
    owner = "kappelmann";
    repo = "isabelle-pide-ai";
    rev = "6618654fc847f2996972e8dd8c546a57d704fb84";
    hash = "sha256-AUVnPSf711xhnJfgSOAN/GxpB9ndpSuJcQe4InKxYN0=";
  };

  nativeBuildInputs = [ isabelle ];
  dontConfigure = true;

  buildPhase = ''
    runHook preBuild

    # Register for scala_build; etc/components pulls in Symbols, AI and MCP.
    export HOME="$TMPDIR/isabelle-home"
    mkdir -p "$HOME"
    isabelle components -u "$PWD"
    isabelle scala_build
    for jar in Symbols/lib/symbols.jar AI/lib/isabelle_pide_ai.jar MCP/lib/isabelle_pide_mcp.jar; do
      test -s "$jar"
    done

    runHook postBuild
  '';

  # etc and src are needed at runtime: Isabelle checks the jars against the
  # sources listed in etc/build.props on every start.
  installPhase = ''
    runHook preInstall

    component="$out/${import ../contrib-dir.nix { inherit stdenv isabelle; }}/${pname}-${version}"
    mkdir -p "$component"
    cp -r etc Symbols AI MCP LICENSE.md ISABELLE_VERSION "$component/"
    rm "$component/AI/clients/pide_ai_cli.ps1"

    runHook postInstall
  '';

  passthru.skills = "${src}/.agents/skills";

  meta = {
    description = "Isabelle PIDE AI component (MCP server and command line client) and agent skills";
    homepage = "https://github.com/kappelmann/isabelle-pide-ai";
    license = lib.licenses.lgpl3Only;
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
}
