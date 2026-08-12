# Helix flake package
#
# `grammarOverlays` can be used to override the normal helix `languages.toml`
# grammars with those from nixpkgs if that behavior is desired using the
# following snippet as an argument to the `.override` of this package. There is
# one extra setting, and that is the `passthru.SHARED_LIB` for the tree-sitter
# grammar. If the tree-sitter parser is built and is not in the file `parser`,
# then this can be set to the required path in the root of the package. Being
# that it is a `passthru` variable, it will not require a rebuild of the
# overridden package should that path change.
#
# Note: This may cause incompatibility overriding all of the grammars like this.
#       Be sure that the nixpkgs grammar works with the version of helix being
#       built here!
#
# ```nix
# grammarOverlays = [
#   (final: prev:
#   builtins.mapAttrs (k: v:
#       pkgs.tree-sitter-grammars."tree-sitter-${k}" or v
#   ) prev)
# ];
# ```
{
  evil-helix,
  rustPlatform,
  gitRev ? null
}: evil-helix.overrideAttrs {
  version = gitRev;
  src = ./.;
  cargoDeps = rustPlatform.importCargoLock {
    lockFile = ./Cargo.lock;
    allowBuiltinFetchGit = true;
  };
  cargoHash = null;
}
