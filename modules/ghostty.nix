# Ghostty config is shared everywhere. The app itself comes from nixpkgs on
# Linux desktops; on macOS install it from ghostty.org (or Homebrew).
# Headless hosts only get the terminfo entry, so SSH from Ghostty works.
{
  lib,
  pkgs,
  config,
  ...
}:

let
  inherit (pkgs.stdenv) isLinux;
  gui = config.dotfiles.gui;
in
{
  programs.ghostty = lib.mkIf gui {
    enable = true;
    package = if isLinux then pkgs.unstable.ghostty else null;
    enableZshIntegration = true;
    settings = {
      theme = "Catppuccin Mocha";
      keybind = [ "ctrl+enter=unbind" ];
    }
    // lib.optionalAttrs isLinux {
      font-family = "DejaVu Sans Mono";
    };
  };

  # ncurses always looks in ~/.terminfo, regardless of environment.
  home.file.".terminfo" = lib.mkIf (!gui && isLinux) {
    source = "${pkgs.ghostty.terminfo}/share/terminfo";
    recursive = true;
  };
}
