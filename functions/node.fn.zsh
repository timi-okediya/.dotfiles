# node.fn.zsh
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

pm.help() {
  cat <<'EOF'

🟢 pm — Node package manager helpers
(auto-detects npm / pnpm / yarn)

PACKAGE MANAGEMENT
  pm.install [pkg...]        Install dependencies
  pm.add [pkg...]            Add dependency
  pm.add.dev [pkg...]        Add dev dependency
  pm.remove [pkg...]         Remove dependency
  pm.update [pkg...]         Update dependencies
  pm.list                    List installed packages (top-level)
  pm.reset                   Remove node_modules + reinstall

SCRIPTS
  pm.run <script>            Run package.json script
  pm.dev                     Run "dev" script
  pm.build                   Run "build" script
  pm.test [args]             Run tests
  pm.lint                    Run linter

INFO / UTILITIES
  pm.which                   Show detected package manager
  pm.version                 Show package manager version
  node.version               Show Node.js version
  node.clean                 Remove node_modules and lockfiles

HELP
  pm.help                    Show this help

EOF
}
