# functions/git.zsh
gpull() {
  git pull origin "${1:-$(git branch --show-current)}"
}

gpush() {
  git push origin "${1:-$(git branch --show-current)}"
}
