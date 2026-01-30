. "$DOTFILES/lib/helpers.zsh"


pm.install() {
  local pm=$(_pm_detect)
  [[ "$pm" == "npm" ]] && npm install "$@" || command "$pm" install "$@"
}

pm.add() {
  local pm=$(_pm_detect)
  [[ "$pm" == "npm" ]] && npm install "$@" || command "$pm" add "$@"
}

pm.add.dev() {
  local pm=$(_pm_detect)
  [[ "$pm" == "npm" ]] && npm install -D "$@" || command "$pm" add -D "$@"
}

pm.remove() {
  local pm=$(_pm_detect)
  [[ "$pm" == "npm" ]] && npm uninstall "$@" || command "$pm" remove "$@"
}

pm.update() {
  local pm=$(_pm_detect)
  [[ "$pm" == "npm" ]] && npm update "$@" || command "$pm" update "$@"
}

pm.list() {
  local pm=$(_pm_detect)
  [[ "$pm" == "npm" ]] && npm list --depth=0 || command "$pm" list
}

pm.run() {
  command "$(_pm_detect)" run "$@"
}

pm.dev()   { pm.run dev; }
pm.build() { pm.run build; }
pm.test()  { pm.run test "$@"; }
pm.lint()  { pm.run lint; }

pm.version() {
  command "$(_pm_detect)" --version
}

pm.which() {
  _pm_detect
}

node.version() {
  node --version
}

node.clean() {
  [[ -d node_modules ]] || return 0
  echo "Removing node_modules and lockfiles…"
  rm -rf node_modules package-lock.json pnpm-lock.yaml yarn.lock
}

pm.reset() {
  echo "Resetting dependencies using $(_pm_detect)…"
  node.clean
  pm.install
}

