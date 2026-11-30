#!/usr/bin/env bash
# Set up the dev environment on a fresh machine (macOS or non-NixOS Linux).
#
#   curl -L <raw url>/bootstrap.sh | bash      # or run from a clone
#
# Env overrides:
#   DOTFILES_REPO  git URL to clone (default: github.com/saevarorn/dotfiles)
#   DOTFILES_DIR   where to clone   (default: ~/Code/dotfiles)
#   DOTFILES_HOST  flake entry      (default: $USER@$(hostname -s))
set -euo pipefail

DOTFILES_REPO=${DOTFILES_REPO:-https://github.com/saevarorn/dotfiles.git}
DOTFILES_DIR=${DOTFILES_DIR:-$HOME/Code/dotfiles}
DOTFILES_HOST=${DOTFILES_HOST:-$USER@$(hostname -s)}

log() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }

# 1. Nix (multi-user install, needs sudo once).
if ! command -v nix >/dev/null 2>&1; then
  if [ -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]; then
    log "Nix installed but not on PATH; sourcing profile"
  else
    log "Installing Nix"
    curl -fsSL https://nixos.org/nix/install | sh -s -- --daemon --yes
  fi
  # shellcheck disable=SC1091
  . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
fi

# Enable flakes for this user (home-manager shells out to `nix`, so the
# flags must live in config, not just on our command line).
NIX_CONF="${XDG_CONFIG_HOME:-$HOME/.config}/nix/nix.conf"
if ! nix config show experimental-features 2>/dev/null | grep -q flakes \
  && ! grep -qs '^experimental-features.*flakes' "$NIX_CONF"; then
  log "Enabling flakes in $NIX_CONF"
  mkdir -p "$(dirname "$NIX_CONF")"
  echo "experimental-features = nix-command flakes" >>"$NIX_CONF"
fi
NIX=nix

# Prebuilt helix binaries. A multi-user Nix daemon only trusts substituters
# from /etc/nix/nix.conf; single-user installs read the user config.
if [ -S /nix/var/nix/daemon-socket/socket ]; then
  CACHE_CONF=/etc/nix/nix.conf
  append() { echo "$1" | sudo tee -a "$CACHE_CONF" >/dev/null; }
else
  CACHE_CONF=$NIX_CONF
  append() { echo "$1" >>"$CACHE_CONF"; }
fi
if ! grep -qs 'helix.cachix.org' "$CACHE_CONF"; then
  log "Adding helix.cachix.org to $CACHE_CONF"
  append "extra-substituters = https://helix.cachix.org"
  append "extra-trusted-public-keys = helix.cachix.org-1:ejp9KQpR1FBI2onstMQ34yogDm4OgU2ru6lIwPvuCVs="
  if [ "$CACHE_CONF" = /etc/nix/nix.conf ]; then
    if [ "$(uname)" = Darwin ]; then
      sudo launchctl kickstart -k system/org.nixos.nix-daemon
    else
      sudo systemctl restart nix-daemon
    fi
  fi
fi

# 2. Repo.
if [ ! -d "$DOTFILES_DIR" ]; then
  log "Cloning $DOTFILES_REPO to $DOTFILES_DIR"
  mkdir -p "$(dirname "$DOTFILES_DIR")"
  if command -v git >/dev/null 2>&1; then
    git clone "$DOTFILES_REPO" "$DOTFILES_DIR"
  else
    $NIX shell nixpkgs#git -c git clone "$DOTFILES_REPO" "$DOTFILES_DIR"
  fi
fi

# 3. First home-manager switch. Afterwards just run `hms`.
log "Switching to $DOTFILES_HOST"
$NIX run "$DOTFILES_DIR#home-manager" -- switch -b backup --flake "$DOTFILES_DIR#$DOTFILES_HOST"

# 4. Login shell.
case "$(basename "${SHELL:-}")" in
  zsh) ;;
  *)
    if [ "$(uname)" = Linux ]; then
      log "Login shell is not zsh. Run: sudo apt install zsh && chsh -s /usr/bin/zsh"
    else
      log "Login shell is not zsh. Run: chsh -s /bin/zsh"
    fi
    ;;
esac

log "Done. Open a new shell."
