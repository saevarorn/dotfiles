# Work MacBook Pro (company managed, home-manager only).
# TODO: confirm username/home once the laptop arrives (might be
# "saevar@varist.com"), and rename the entry in flake.nix to match
# "<user>@<hostname -s>".
{
  system = "aarch64-darwin";
  username = "saevar";
  homeDirectory = "/Users/saevar";
  modules = [
    {
      dotfiles.work = true;
      dotfiles.gui = true;
    }
  ];
}
