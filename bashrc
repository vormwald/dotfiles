# Bash config for Omarchy (Linux). macOS uses zshrc instead; see mise.linux.toml.

# If not running interactively, don't do anything (leave this at the top of this file)
[[ $- != *i* ]] && return

# Omarchy's defaults: aliases, functions, and init for mise, starship, zoxide, and fzf.
# Don't edit those files directly; override them below.
if [[ -f ~/.local/share/omarchy/default/bash/rc ]]; then
  # shellcheck source=/dev/null # provided by Omarchy
  source ~/.local/share/omarchy/default/bash/rc
else
  # Not on Omarchy: do the init it would have done.
  command -v mise >/dev/null && eval "$(mise activate bash)"
  command -v starship >/dev/null && eval "$(starship init bash)"
  command -v zoxide >/dev/null && eval "$(zoxide init bash)"
  command -v fzf >/dev/null && eval "$(fzf --bash)"
fi

export VISUAL='nvim'
export EDITOR="$VISUAL"

# History: bigger, deduped, shared across sessions, and
# "type a prefix, press up, cycle matches" (like zshrc).
HISTSIZE=50000
HISTFILESIZE=50000
HISTCONTROL=ignoreboth:erasedups
shopt -s histappend
PROMPT_COMMAND="history -a; history -c; history -r${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
bind '"\e[A": history-search-backward'
bind '"\e[B": history-search-forward'

# PATH: personal bins first.
export PATH="$HOME/bin:$HOME/.bin:$HOME/.local/bin:$PATH"

# aliases (shared with zsh)
# shellcheck source=aliases
[[ -f ~/.aliases ]] && source ~/.aliases

# Local, machine-specific overrides (not tracked in dotfiles)
# shellcheck source=/dev/null # optional, machine-specific
[[ -f ~/.bashrc.local ]] && source ~/.bashrc.local
