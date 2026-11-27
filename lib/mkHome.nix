# Turns a host file (see hosts/) into a homeConfiguration.
{ inputs }:
hostFile:
let
  host = import hostFile;
  pkgs = import inputs.nixpkgs {
    inherit (host) system;
    config.allowUnfree = true;
    overlays = [ (import ./overlay.nix { inherit inputs; }) ];
  };
in
inputs.home-manager.lib.homeManagerConfiguration {
  inherit pkgs;
  modules = [
    ../modules
    {
      home.username = host.username;
      home.homeDirectory = host.homeDirectory;
      home.stateVersion = host.stateVersion or "26.05";
      programs.home-manager.enable = true;
    }
  ]
  ++ (host.modules or [ ]);
}
