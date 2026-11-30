# Try the dotfiles in a throwaway Ubuntu box (uses the devbox host config):
#
#   docker build -t dotfiles .
#   docker run -it --rm dotfiles
FROM ubuntu:24.04

RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl git sudo xz-utils zsh \
 && rm -rf /var/lib/apt/lists/* \
 && userdel -r ubuntu \
 && useradd -m -u 1000 -s /usr/bin/zsh saevar \
 && echo 'saevar ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/saevar \
 && mkdir -m 0755 /nix && chown saevar /nix

USER saevar
WORKDIR /home/saevar
ENV USER=saevar LANG=C.UTF-8

# Single-user Nix: containers have no systemd for the multi-user daemon.
RUN curl -fsSL https://nixos.org/nix/install | sh -s -- --no-daemon --yes

COPY --chown=saevar . /home/saevar/Code/dotfiles

RUN . ~/.nix-profile/etc/profile.d/nix.sh \
 && DOTFILES_HOST=saevar@devbox ~/Code/dotfiles/bootstrap.sh

CMD ["zsh", "-l"]
