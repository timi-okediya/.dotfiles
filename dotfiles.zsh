#!/usr/bin/env zsh
# Source this file from .zshrc: source /path/to/.dotfiles/dotfiles.zsh

[[ -n ${DOTFILES_LOADED:-} ]] && return 0
typeset -g DOTFILES_LOADED=1

typeset -g DOTFILES_DIR="${${(%):-%N}:A:h}"
typeset -g DOTFILES_ZSH_DIR="$DOTFILES_DIR/zsh"

source "$DOTFILES_ZSH_DIR/lib/helpers.zsh"

if [[ -d "$DOTFILES_DIR/bin" && ":$PATH:" != *":$DOTFILES_DIR/bin:"* ]]; then
  export PATH="$DOTFILES_DIR/bin:$PATH"
fi

for file in "$DOTFILES_ZSH_DIR"/aliases/*.zsh(N); do
  source "$file"
done

for file in "$DOTFILES_ZSH_DIR"/functions/*.zsh(N); do
  source "$file"
done
