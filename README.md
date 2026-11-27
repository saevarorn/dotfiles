# dotfiles

Dev environment for all my machines, via Nix + standalone home-manager.

- `modules/default.nix`: shared config
- `hosts/<name>.nix`: per-machine settings (system, user, extra modules)
- `config/`: raw config files linked into `~/.config`

## New machine

```sh
./bootstrap.sh   # installs Nix if missing, then runs the first switch
```

Then add `hosts/<name>.nix` and a `"<user>@<hostname -s>"` entry in `flake.nix`.

## Day to day

```sh
hms                       # apply changes
nix flake update && hms   # update everything
```
