# Exposes nixpkgs-unstable as `pkgs.unstable.*` and flake-provided packages
# as `pkgs.flakePkgs.*`, so modules don't need `inputs` directly.
{ inputs }:
final: prev:
let
  system = final.stdenv.hostPlatform.system;
in
{
  unstable = import inputs.nixpkgs-unstable {
    inherit system;
    config.allowUnfree = true;
  };

  flakePkgs = {
    helix = inputs.helix-flake.packages.${system}.default;
    herdr = inputs.herdr.packages.${system}.default or null;
  };
}
