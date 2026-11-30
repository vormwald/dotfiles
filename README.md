# Mike's dotfiles

Configuration files managed by [mise](https://mise.jdx.dev/dotfiles.html), for
macOS and [Omarchy](https://omarchy.org) (Linux).

## How it's organized

- `mise.toml`: dotfiles and setup shared by every machine.
- `mise.macos.toml` and `mise.linux.toml`: per-OS additions. `.miserc.toml`
  turns on mise's `auto_env`, so only the current OS's file loads.
- Shells: each OS uses its native one. macOS gets zsh (`zshrc`). Omarchy gets
  bash (`bashrc`), layered on Omarchy's own bash defaults. Both share `aliases`.
- Packages: Homebrew (`Brewfile`) is macOS-only. Omarchy manages its own
  packages with pacman/AUR and already ships most of what's in the Brewfile.
- Editors: Neovim is the default (`$EDITOR` and Git's editor). The classic
  `vimrc` is still linked for plain Vim.
- Theming: on Omarchy, Neovim (`config/nvim/lua/config/theme.lua`) and Ghostty
  follow the current Omarchy theme and update live when it changes. On macOS,
  with no Omarchy theme present, both use Tomorrow Night (tairiki in Neovim).

## Set up a machine

On macOS, install [Homebrew](https://brew.sh), then install mise and Git:

```sh
brew install mise git
```

On Omarchy, Git and mise are already installed. Move the stock `~/.bashrc`
and `~/.config/ghostty/config` aside first; the repo versions replace them.

Clone the repository, trust its configuration, and preview the links:

```sh
git clone https://github.com/vormwald/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
mise trust
mise dot apply --dry-run
```

Run setup. On macOS this also installs the Brewfile. Everywhere, it clones
minpac (and the zsh plugins on macOS), links the dotfiles, and installs the
tools declared in `config/mise/config.toml`:

```sh
mise run setup
```

If an existing file conflicts, compare it with the repository version and
move it to a backup before retrying. Avoid `--force` unless you intend to
replace the conflicting files.

Start a new shell session after setup. For the Vim configuration, open Vim
and run `:PackUpdate` to install its plugins.

## Update the configuration

Edit the source files in this repository. Linked files take effect as soon
as their application reloads them. After adding mappings to a `mise*.toml`, run:

```sh
mise -C ~/.dotfiles dot apply --dry-run
mise -C ~/.dotfiles dot apply
```

Run `mise run check` before committing. It lints the shell, Git, Neovim and
Ghostty configs and checks the dotfile mappings for both OSes.

On macOS, run `mise -C ~/.dotfiles run brew` after changing `Brewfile`.
Run `mise install` after changing tool versions in `config/mise/config.toml`.
Use `mise use -g TOOL@VERSION` to update a global tool through its linked config.

Keep machine-specific settings out of the repo, in `~/.zshrc.local` (macOS),
`~/.bashrc.local` (Omarchy), `~/.gitconfig.local`, and
`~/.config/mise/config.local.toml`.
