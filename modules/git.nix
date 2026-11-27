{ pkgs, config, ... }:

{
  programs.git = {
    enable = true;
    settings = {
      user = {
        inherit (config.dotfiles) name email;
      };
      init.defaultBranch = "main";
      alias.lg = "log --oneline --graph";
      url."git@github.com:".insteadOf = "gh:";
    };
    ignores = [ "**/.claude/settings.local.json" ];
  };

  programs.delta = {
    enable = true;
    enableGitIntegration = true;
  };

  home.packages = with pkgs; [
    gh
    unstable.jujutsu
  ];
}
