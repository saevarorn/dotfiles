{ ... }:

{
  programs.starship = {
    enable = true;
    settings = {
      add_newline = true;
      # Show user@host only over SSH, so it's obvious which machine you're on.
      hostname.ssh_only = true;
      username.show_always = false;
    };
  };
}
