# Terminal multiplexer. Self-contained so it can be swapped for rex later.
{ lib, pkgs, ... }:

{
  home.packages = lib.optional (pkgs.flakePkgs.herdr != null) pkgs.flakePkgs.herdr;

  xdg.configFile."herdr/config.toml".source = ../config/herdr/config.toml;
}
