# Install (full Nix home-manager setup)

```bash
# Install nix
sh <(curl -L https://nixos.org/nix/install)

# Install home manager
# nix-channel --add https://github.com/nix-community/home-manager/archive/master.tar.gz home-manager
# nix-channel --add nixpkgs https://nixos.org/channels/nixpkgs-unstable nixpkgs

# Pinned channels, preferred rn
# See: https://status.nixos.org/
nix-channel --add https://nixos.org/channels/nixpkgs-unstable nixpkgs
nix-channel --add https://github.com/nix-community/home-manager/archive/master.tar.gz home-manager
nix-channel --update
nix-shell '<home-manager>' -A install

# Show some basic info about your machine
nix-shell --packages nix-info --run "nix-info --host-os --markdown --sandbox"

# nixpkgs version
nix-instantiate --eval -E '(import <nixpkgs> {}).lib.version'

# home-manager version
home-manager --version

cd ~/.config/home-manager
rm -rf ~/.config/home-manager/*
git clone git@github.com:cvoege/nix.git .

home-manager switch
nix-env -iA devenv -f https://github.com/NixOS/nixpkgs/tarball/nixpkgs-unstable
```

## Seed app settings from the base files

home-manager only symlinks each `settings-base.json` into place; the real
settings files stay writable and have to be seeded by hand on a new machine.

```bash
# Claude Code: strip the commented-out hook lines so the result is valid JSON
sed '/^[[:space:]]*\/\//d' ~/.claude/settings-base.json > ~/.claude/settings.json

# pi (already plain JSON)
install -m 644 ~/.pi/agent/settings-base.json ~/.pi/agent/settings.json

# Zed (it reads comments fine, so copy it as-is)
install -m 600 ~/.config/zed/settings-base.json ~/.config/zed/settings.json
```

If a Claude `settings.json` already exists, deep-merge instead (base wins;
arrays such as `permissions.allow` are replaced, not combined):

```bash
f=~/.claude/settings.json
jq -s '.[0] * .[1]' "$f" <(sed '/^[[:space:]]*\/\//d' ~/.claude/settings-base.json) > "$f.tmp" && mv "$f.tmp" "$f"
```

# Update

```bash
# sudo nix-channel --update
# See https://nix-community.github.io/home-manager/#sec-install-standalone for tar.gz
nix-channel --add https://nixos.org/channels/nixpkgs-unstable nixpkgs
nix-channel --add https://github.com/nix-community/home-manager/archive/master.tar.gz home-manager
nix-channel --update
nix-shell '<home-manager>' -A install
home-manager switch
```

# `git stack` (no Nix required)

The PR-stacking utility in `bin/` is plain bash and works without Nix or
home-manager. It just needs `git`, the GitHub CLI (`gh`), and `jq` on PATH.

```bash
git clone git@github.com:cvoege/nix.git
cd nix
./bin/install.sh            # symlinks `git stack` into ~/.local/bin
git stack --help
```

`BINDIR=~/bin ./bin/install.sh` installs elsewhere. Home-manager users get the
same scripts wired up automatically via `home.nix` (no install.sh needed).
