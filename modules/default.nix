# Entry point for every machine. Host-specific values are set through the
# `dotfiles.*` options from hosts/<name>.nix (or from a NixOS repo).
{ lib, config, ... }:

{
  imports = [
    ./cli.nix
    ./editor/helix.nix
    ./ghostty.nix
    ./git.nix
    ./herdr.nix
    ./shell/direnv.nix
    ./shell/starship.nix
    ./shell/zsh.nix
    ./work.nix
  ];

  options.dotfiles = {
    work = lib.mkEnableOption "work profile (Varist helpers, work email)";

    gui = lib.mkEnableOption "graphical session (terminal emulator, clipboard tools)";

    name = lib.mkOption {
      type = lib.types.str;
      default = "Sævar Örn Kjartansson";
    };

    email = lib.mkOption {
      type = lib.types.str;
      default = if config.dotfiles.work then "saevar@varist.com" else "saevar90@gmail.com";
      defaultText = lib.literalMD "work or personal address, depending on `dotfiles.work`";
    };
  };
}
