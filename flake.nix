{
  description = "Portable development environment (standalone home-manager)";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # No nixpkgs follows: helix's own pin matches the prebuilt binaries on
    # helix.cachix.org (added by bootstrap.sh), so it isn't compiled locally.
    helix-flake.url = "github:helix-editor/helix";

    herdr = {
      url = "github:herdrdev/herdr-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { self, nixpkgs, ... }@inputs:
    let
      lib = nixpkgs.lib;
      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = lib.genAttrs systems;

      mkHome = import ./lib/mkHome.nix { inherit inputs; };

      # One entry per machine. The attribute name must be "<user>@<hostname>"
      # so `home-manager switch --flake .` picks it up without arguments.
      hosts = {
        "saevar@devbox" = ./hosts/devbox.nix;
        "saevar@macbook" = ./hosts/macbook.nix;
      };
    in
    {
      homeConfigurations = lib.mapAttrs (_: mkHome) hosts;

      # For NixOS repos that embed home-manager: import this into
      # home-manager.users.<name>.imports, and add `overlays.default` to
      # nixpkgs.overlays (it provides everything the modules need).
      homeModules.default = ./modules;
      overlays.default = import ./lib/overlay.nix { inherit inputs; };

      # `nix run .#home-manager`: the CLI matching the pinned release.
      packages = forAllSystems (system: {
        home-manager = inputs.home-manager.packages.${system}.default;
      });

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);

      # `nix flake check` builds every host for the current system.
      checks = forAllSystems (
        system:
        lib.mapAttrs (_: hc: hc.activationPackage) (
          lib.filterAttrs (_: hc: hc.pkgs.stdenv.hostPlatform.system == system) self.homeConfigurations
        )
      );
    };
}
