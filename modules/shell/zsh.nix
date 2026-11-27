{
  lib,
  pkgs,
  config,
  ...
}:

{
  home.packages = [ pkgs.fzf ];

  home.sessionPath = [
    "${config.home.homeDirectory}/.local/bin"
    "${config.home.homeDirectory}/.local/share/pnpm/bin"
  ];

  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;

    initContent = ''
      set -o vi

      bindkey "^F" autosuggest-accept
      zstyle ':completion:*' special-dirs true

      source ${pkgs.fzf}/share/fzf/key-bindings.zsh
      source ${pkgs.fzf}/share/fzf/completion.zsh

      # disable <esc>c fzf that conflicts with vi bindings
      bindkey -r -M vicmd '\ec'
      bindkey -r -M viins '\ec'

      for cmd in gh uv just; do
        if (( $+commands[$cmd] )); then
          case $cmd in
            gh)   eval "$(gh completion -s zsh)" ;;
            uv)   eval "$(uv generate-shell-completion zsh)" ;;
            just) eval "$(just --completions zsh)" ;;
          esac
        fi
      done

      # ~repo points at the root of the current git repository.
      chpwd() {
        if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
          hash -d repo="$(git rev-parse --show-toplevel)"
        else
          hash -d repo 2>/dev/null
        fi
      }

      py() {
        uv tool run --python 3.15 --with httpx --with pydantic --with aiohttp ipython
      }

      vim() {
        read -sk1 "answer?Did you mean hx? [yn] "
        echo
        if [[ "$answer" =~ "^[nN]$" ]]; then
          command vim "$@"
        fi
      }
    '';

    shellAliases = {
      l = "ls -l";
      ll = "ls -l";
      la = "ls -lAh";
      nd = "nix develop --command zsh";
      tree = "tree --gitignore";
      hms = "home-manager switch --flake ${config.home.homeDirectory}/Code/dotfiles";
    };
  };
}
