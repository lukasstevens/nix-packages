{ pkgs, isabelle }:

let
  contribDir = import ./contrib-dir.nix { inherit (pkgs) stdenv; inherit isabelle; };
  pideAi = pkgs.callPackage ./components/pide-ai.nix { inherit isabelle; };
  withComponents = isabelle.withComponents (components:
    [
      pideAi
      (pkgs.callPackage ./components/afp.nix { inherit isabelle; })
      # From the Isabelle package's own nixpkgs, i.e. the Isabelle2026 PR.
      (components.isabelle-linter.overrideAttrs (old: {
        postFixup = (old.postFixup or "") + pkgs.lib.optionalString pkgs.stdenv.hostPlatform.isDarwin ''
          mkdir -p $out/${contribDir}
          mv $out/share/${isabelle.dirname}/contrib/* $out/${contribDir}/
          rmdir $out/share/${isabelle.dirname}/contrib
        '';
      }))
    ]);
  # The client only needs bash; withComponents drops component bin dirs.
  # The wrapper fills in the port from PIDE_AI_PORT unless one is given.
  pideAiCli = pkgs.writeShellScriptBin "pide_ai_cli" ''
    cli=${pideAi}/${contribDir}/${pideAi.pname}-${pideAi.version}/AI/clients/pide_ai_cli
    if [[ "''${1:-}" =~ ^[0-9]+$ ]]; then
      exec ${pkgs.bash}/bin/bash "$cli" "$@"
    fi
    if [[ -z "''${PIDE_AI_PORT:-}" ]]; then
      echo "pide_ai_cli: PIDE_AI_PORT is not set; pass the port as first argument" >&2
      exit 2
    fi
    exec ${pkgs.bash}/bin/bash "$cli" "$PIDE_AI_PORT" "$@"
  '';
in
withComponents.overrideAttrs (old: {
  passthru = (old.passthru or {}) // {
    inherit pideAi pideAiCli;
    inherit (isabelle) version;
  };
})
