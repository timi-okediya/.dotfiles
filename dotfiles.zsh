# .dotfiles/dotfiles.zsh

# Prevent double-loading
[[ -n "$DOTFILES_LOADED" ]] && return
export DOTFILES_LOADED=1

DOTFILES_DIR="$HOME/.dotfiles"

# --- PATH ---
if [[ ":$PATH:" != *":$DOTFILES_DIR/scripts/bin:"* ]]; then
  export PATH="$DOTFILES_DIR/scripts/bin:$PATH"
fi

# --- helpers (internal) ---
source "$DOTFILES_DIR/lib/helpers.zsh"

# --- aliases ---
for file in "$DOTFILES_DIR"/aliases/*.zsh(N); do
  source "$file"
done

# --- functions ---
for file in "$DOTFILES_DIR"/functions/*.zsh(N); do
  source "$file"
done
