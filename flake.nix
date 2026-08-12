{
  description = "A post-modern text editor.";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs = {
    self,
    nixpkgs,
    ...
  }: let
    inherit (nixpkgs) lib;

    forEachSystem = fn: nixpkgs.lib.genAttrs lib.systems.flakeExposed (system: fn system nixpkgs.legacyPackages.${system});
    gitRev = self.rev or self.dirtyRev or null;
  in {
    packages = forEachSystem (system: pkgs: {
      default = self.packages.${system}.evil-helix;
      evil-helix = pkgs.callPackage ./default.nix {inherit gitRev;};
    });
    checks = forEachSystem (system: pkgs: let
      msrvToolchain = pkgs.pkgsBuildHost.rust-bin.fromRustupToolchainFile ./rust-toolchain.toml;
      msrvPlatform = pkgs.makeRustPlatform {
        cargo = msrvToolchain;
        rustc = msrvToolchain;
      };

      default = self.overlays.helix;
    };
  };
  nixConfig = {
    extra-substituters = ["https://helix.cachix.org"];
    extra-trusted-public-keys = ["helix.cachix.org-1:ejp9KQpR1FBI2onstMQ34yogDm4OgU2ru6lIwPvuCVs="];
  };
}
