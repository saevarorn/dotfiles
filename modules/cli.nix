# General command-line tools.
{
  lib,
  pkgs,
  config,
  ...
}:

let
  linuxGui = pkgs.stdenv.isLinux && config.dotfiles.gui;
in
{
  home.packages =
    with pkgs;
    [
      ripgrep
      fd
      jq
      tree
      htop
    ]
    ++ lib.optionals linuxGui [
      wl-clipboard
      xdg-utils
    ];

  programs.zsh.shellAliases = lib.mkIf linuxGui {
    open = "xdg-open";
  };
}
