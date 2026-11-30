# Repository Guidelines

## Project Structure

This repository manages personal dotfiles for macOS and Omarchy Linux. Put shared mappings and setup in `mise.toml` and OS-specific additions in `mise.macos.toml` or `mise.linux.toml`. The `.miserc.toml` setting `auto_env` selects the current OS configuration. Keep macOS shell settings in `zshrc`, Omarchy shell settings in `bashrc`, and commands usable by both shells in `aliases`. The `Brewfile` serves macOS.

Application settings live in `config/`. Neovim starts at `config/nvim/init.lua`, with core settings in `lua/config/`, reusable functions in `lua/functions/`, and plugin specs in `lua/plugins/`, all relative to `config/nvim/`. Mise renders the Ghostty working-directory setting from `templates/ghostty/`. Repo tasks live in `mise-tasks/`.

## Setup and Development

- Run `mise trust` after reviewing the configuration in a fresh checkout.
- Run `mise dot apply --dry-run` to preview links and check for conflicts. Run `mise dot apply` to apply reviewed mapping changes.
- Run `mise run setup` to clone bootstrap repositories, link dotfiles, and install tools. On macOS, setup also installs Homebrew packages.
- Run `mise run brew` on macOS after editing `Brewfile`. Run `mise install` after updating tool versions in `config/mise/config.toml`.
- `setup` and `brew` install and upgrade packages on the real machine. Don't run them to test a change: `mise run <task> --dry-run` still runs the subtasks. Inspect tasks with `mise tasks ls` and dotfile changes with `mise dot apply --dry-run` instead.
- `symlink-each` entries (such as `config/nvim/lua`) link files one by one, so a new file there takes effect only after `mise dot apply`.

## Style and Verification

Use two-space indentation in shell blocks and Lua. Follow `config/nvim/stylua.toml` for Lua formatting, including preferred single quotes. Use descriptive lowercase Lua module names such as `theme_fallback.lua`.

Always run `mise run check` before completing a task, and fix any failures it reports. It checks shell syntax, shellcheck (any finding fails; disable an intentional one inline with a reason), `gitconfig` parsing, stylua formatting, each OS's dotfile mappings against an empty home directory, this machine's `mise dot apply --dry-run`, Neovim startup, and the Ghostty config. Steps whose tool isn't installed are skipped. Run `stylua config/nvim` to fix formatting failures. For behavior changes, also reload the affected app or start a fresh shell on the target OS.

## Cross-Platform Rules

- Every shared file must work on both macOS and Omarchy. Don't hardcode `/Users/...` or `/opt/homebrew/...`: use `~` or `$HOME`, and guard macOS-only lines with `[[ "$OSTYPE" == darwin* ]]` or a path-existence check.
- Keep the GitHub credential helper in `gitconfig` as `!gh auth git-credential`. `gh auth setup-git` rewrites it to an absolute Homebrew path that breaks on Linux.
- Theming: Neovim follows the Omarchy theme through `lua/config/theme.lua`, and Ghostty follows it through its optional `config-file` include. Don't call `colorscheme` directly in plugin specs. Change the macOS fallback in `lua/config/theme_fallback.lua`, and add Omarchy theme plugins to `lua/plugins/omarchy_theme.lua`.

## Commits and Pull Requests

Use a short, action-oriented subject such as “Add starship prompt config”. The `gitmessage` template suggests a 50-character subject and a body wrapped at 72 characters. In the PR, explain why the change is needed, note affected platforms and verification, and link the ticket when one exists.

## Local Configuration

Keep credentials and machine-specific settings in local overrides such as `~/.gitconfig.local`, `~/.zshrc.local`, `~/.bashrc.local`, or `~/.config/mise/config.local.toml`. These files can hold secrets: never copy their contents into the repository.
