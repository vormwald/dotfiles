Mike's Dotfiles
===============

Managed with [mise dotfiles](https://mise.jdx.dev/dotfiles.html). This replaced
thoughtbot's [rcm](https://github.com/thoughtbot/rcm), which used to symlink
everything in this repo into `$HOME`.

Bash is the shared shell across [Omarchy](https://omarchy.org) (Linux) and macOS.
`~/.bashrc` itself is **not** tracked here — Omarchy owns it on Linux — so each
machine's `~/.bashrc` just needs to source the shared aliases:

    [ -f ~/.aliases ] && source ~/.aliases

What's managed
---------------

Everywhere (`mise.toml`):

- `config/nvim` -> `~/.config/nvim`
- `config/herdr/config.toml` -> `~/.config/herdr/config.toml`
- `bash/aliases` -> `~/.aliases`
- `vimrc` -> `~/.vimrc`
- `gitmessage` -> `~/.gitmessage`
- `git_template` -> `~/.git_template`
- `gemrc` -> `~/.gemrc`

macOS only (`mise.macos.toml`). This file only loads on macOS (mise's
[platform-specific config
files](https://mise.jdx.dev/configuration/environments.html#platform-environments)),
so it's invisible on Omarchy, which owns these itself:

- `gitconfig` -> `~/.gitconfig`
- `tmux.conf` -> `~/.tmux.conf`, `tmux.mac.conf` -> `~/.tmux.mac.conf`
- `config/ghostty/config` -> `~/.config/ghostty/config`
- `config/alacritty/alacritty.yml` -> `~/.config/alacritty/alacritty.yml`
- `[bootstrap.packages]` — Homebrew formulae (Omarchy uses pacman/AUR)

Omarchy's own Hyprland/Waybar/Walker config is intentionally left alone — it's
managed by Omarchy itself, not this repo.

Install
-------

Install [mise](https://mise.jdx.dev) first (Mac: `brew install mise`; Omarchy:
already installed).

    git clone https://github.com/vormwald/dotfiles.git ~/code/dotfiles
    cd ~/code/dotfiles
    mise trust
    mise bootstrap dotfiles apply             # symlinks/renders configs into $HOME
    mise bootstrap packages apply -E macos    # macOS only: installs Homebrew formulae

`mise bootstrap` (no subcommand) runs packages + dotfiles + everything else
mise knows how to bootstrap in one shot. See `mise bootstrap --help`.

`-E macos` is only needed until mise 2027.6.0 ships, at which point
`mise.macos.toml` loads automatically on macOS without the flag. Until then,
add `export MISE_AUTO_ENV=true` to your Mac's `~/.bashrc` and plain
`mise bootstrap` picks up `mise.macos.toml` on its own.

Useful commands
----------------

    mise bootstrap dotfiles status                    # what's applied / out of sync
    mise bootstrap dotfiles apply --dry-run            # preview changes before writing
    mise bootstrap packages status -E macos            # which brew formulae are missing (macOS)

Local, machine-specific aliases that shouldn't be tracked in git go in
`~/.aliases.local` (sourced automatically by `~/.aliases`). Secrets and other
shell setup go straight in that machine's `~/.bashrc`.
