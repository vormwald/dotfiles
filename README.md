# Mike's dotfiles

Configuration files managed by [mise](https://mise.jdx.dev/dotfiles.html).

## Set up a machine

On macOS, install [Homebrew](https://brew.sh), then install mise and Git:

```sh
brew install mise git
```

On Linux ([Omarchy](https://omarchy.org)), Git and mise are already installed;
install the system packages you need from `Brewfile` with pacman/AUR. The
Homebrew task runs only on macOS.

Each OS uses its native shell: zsh on macOS (`zshrc`, linked by
`mise.macos.toml`) and bash on Omarchy (`bashrc`, linked by `mise.linux.toml`,
on top of Omarchy's own bash defaults). `.miserc.toml` turns on mise's
`auto_env` so the right platform file loads. Both shells share `aliases`.
On Omarchy, move the stock `~/.bashrc` aside before the first apply.

Theming: on Omarchy, Neovim (`config/nvim/lua/config/theme.lua`) and Ghostty
follow the current Omarchy theme and update live when it changes. On macOS,
with no Omarchy theme present, both fall back to Tomorrow Night (tairiki in
Neovim).

Clone the repository, trust its configuration, and preview the links:

```sh
git clone https://github.com/vormwald/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
mise trust
mise dot apply --dry-run
```

Install packages, clone minpac and zsh plugins, link the dotfiles, and install
the tools declared in `config/mise/config.toml`:

```sh
mise run setup
```

If an existing file conflicts, compare it with the repository version and
move it to a backup before retrying. Avoid `--force` unless you intend to
replace the conflicting files. Existing links to this checkout can stay.

Start a new shell session after setup. For the Vim configuration, open Vim
and run `:PackUpdate` to install its plugins.

## Migrate an existing checkout

From this repository, preview and apply the mappings:

```sh
mise trust
mise dot apply --dry-run
mise dot apply
mise dot status
```

The mappings reuse rcm's file links and link files individually inside
configuration directories. Other files in those directories stay in place.
The global mise config is now stored at `config/mise/config.toml`; compare
any existing `~/.config/mise/config.toml` before replacing it with a link.

After verifying the links, you can uninstall rcm:

```sh
brew uninstall rcm
brew untap thoughtbot/formulae
```

Skip the untap command if you use other formulae from that tap.

## Update the configuration

Edit the source files in this repository. Linked files take effect as soon
as their application reloads them. After adding mappings to `mise.toml`, run:

```sh
mise -C ~/.dotfiles dot apply --dry-run
mise -C ~/.dotfiles dot apply
```

Run `mise -C ~/.dotfiles run brew` after changing `Brewfile`.
Run `mise install` after changing tool versions in `config/mise/config.toml`.
Use `mise use -g TOOL@VERSION` to update a global tool through its linked config.

Keep machine-specific shell and Git settings in `~/.zshrc.local` (macOS),
`~/.bashrc.local` (Omarchy), and `~/.gitconfig.local`. Put machine-specific mise settings in
`~/.config/mise/config.local.toml`.
