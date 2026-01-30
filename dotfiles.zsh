# .dotfiles/dotfiles.zsh

# Prevent double-loading
[[ -n "$DOTFILES_LOADED" ]] && return
DOTFILES_LOADED=1  # Remove 'export'

DOTFILES_DIR="$HOME/.dotfiles"

# --- helpers (internal) ---
source "$DOTFILES_DIR/lib/helpers.zsh"

# --- PATH ---
if [[ ":$PATH:" != *":$DOTFILES_DIR/scripts/bin:"* ]]; then
  export PATH="$DOTFILES_DIR/scripts/bin:$PATH"
fi

# --- aliases ---
for file in "$DOTFILES_DIR"/aliases/*.aliases.zsh(N); do
  source "$file"
done

# --- functions ---
for file in "$DOTFILES_DIR"/functions/*.fn.zsh(N); do
  source "$file"
done
