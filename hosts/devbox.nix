# Headless Ubuntu dev machine in the data centre.
# TODO: rename the entry in flake.nix to the machine's real `hostname -s`.
{
  system = "x86_64-linux";
  username = "saevar";
  homeDirectory = "/home/saevar";
  modules = [
    {
      dotfiles.work = true;
      dotfiles.gui = false;
      # Non-NixOS Linux: sets XDG_DATA_DIRS, locale archive etc.
      targets.genericLinux.enable = true;
    }
  ];
}
