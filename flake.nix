{
  description = "Custom packages for Lukas Stevens' Nix configurations";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    # Isabelle2026 (NixOS/nixpkgs#579996); drop once it is merged.
    nixpkgs-isabelle.url = "github:jvanbruegge/nixpkgs/a7c9560406798e4e2db0082426c4a52f86be5a4a";
  };

  outputs = { self, nixpkgs, nixpkgs-isabelle }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in {
      overlays.default = final: prev: {
        pi = final.callPackage ./pkgs/pi-coding-agent {};
        pi-subagents = final.pi.extensions.subagents;
        pi-processes = final.pi.extensions.processes;
        isabelle-with-pide-ai = final.callPackage ./pkgs/isabelle/with-pide-ai.nix {
          isabelle =
            let isabellePkgs = import nixpkgs-isabelle {
              system = final.stdenv.hostPlatform.system;
            };
              # Poly/ML's socket tests and Isabelle's build use localhost
              # sockets, which the Darwin build sandbox blocks by default.
              allowLocalNetworking = { __darwinAllowLocalNetworking = true; };
            in (isabellePkgs.isabelle.override {
              polyml = isabellePkgs.polyml.overrideAttrs (allowLocalNetworking // {
                # Test193 binds a Unix socket in /var/tmp (P_tmpdir), which
                # the Darwin build sandbox does not allow writing to.
                preCheck = final.lib.optionalString final.stdenv.hostPlatform.isDarwin ''
                  rm Tests/Succeed/Test193.ML
                '';
              });
            }).overrideAttrs allowLocalNetworking;
        };
      };

      packages = forAllSystems (system:
        let
          pkgs = import nixpkgs {
            inherit system;
            overlays = [ self.overlays.default ];
          };
        in {
          inherit (pkgs) pi pi-subagents pi-processes isabelle-with-pide-ai;
          pi-with-subagents = pkgs.pi.withExtensions (extensions: [ extensions.subagents ]);
        });
    };
}
