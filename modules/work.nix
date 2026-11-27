# Varist-specific helpers, enabled with `dotfiles.work = true`.
{
  lib,
  config,
  ...
}:

lib.mkIf config.dotfiles.work {
  programs.git.settings.url."git@github.com:varist-dev/".insteadOf = "varist:";

  programs.zsh.initContent = ''
    run-ntd() {
      if [ -z "$1" ]; then
        echo "Usage: run-ntd <version> [args...]"
        return 1
      fi
      local version=$1
      shift
      "ntd.$version" -debug_deffile=$HOME/Code/vse-python/def/antivir-v2.def "$@"
    }

    # Download samples by hash, from arguments or stdin (one per line).
    download-samples() {
      local base=https://sample-collection-gateway.collective.varist.dev/sample
      if [ $# -eq 0 ]; then
        while read -r line; do wget "$base/$line"; done
      else
        for arg in "$@"; do wget "$base/$arg"; done
      fi
    }
  '';
}
