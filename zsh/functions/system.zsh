system.update() {
  sudo apt update && sudo apt upgrade -y
}

system.clean() {
  sudo apt autoremove -y && sudo apt autoclean
}

system.reload() {
  source ~/.zshrc
}

# safer rm
system.rm() {
  command rm -i "$@"
}

system.info() {
  command_exists neofetch && neofetch || uname -a
}

system.ports() {
  sudo lsof -i -P -n | grep LISTEN
}

system.disk() {
  df -h
}

system.mem() {
  free -h
}

system.killport() {
  [[ -z "$1" ]] && echo "Usage: system.killport <port>" && return 1
  sudo fuser -k "${1}/tcp"
}


history.nuke() {
  echo "Clearing current shell history..."
  history -c
  clear
  echo "Session history cleared"
}

history.nuke.preview() {
  echo "History files found:"
  find "$HOME" -maxdepth 1 -type f -name ".*history*"
}

history.nuke.all() {
  echo "This will permanently delete ALL shell / REPL history files."
  local reply
  read -q "reply?Continue? (y/N) "
  echo
  [[ "$reply" != [Yy] ]] && {
    echo "Aborted."
    return 1
  }

  echo "Clearing in-memory history..."
  history -c 2>/dev/null

  local files=(
    "$HOME/.bash_history"
    "$HOME/.zsh_history"
    "$HOME/.python_history"
    "$HOME/.node_repl_history"
    "$HOME/.psql_history"
    "$HOME/.mysql_history"
    "$HOME/.sqlite_history"
    "$HOME/.rediscli_history"
    "$HOME/.irb_history"
  )

  echo "Deleting known history files..."
  for f in "${files[@]}"; do
    [[ -f "$f" ]] && rm -f "$f" && echo "🗑  Removed $f"
  done

  echo "Deleting remaining .*history* files..."
  find "$HOME" -maxdepth 1 -type f -name ".*history*" -exec rm -f {} \;

  clear
  echo "All history nuked"
}

history.help() {
  echo "Available history commands:"
  typeset -f | grep '^history\.' | sed 's/().*//'
}
