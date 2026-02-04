# mongodb.fn.zsh
# MongoDB helpers for WSL / Linux
# Local mode uses system mongod service
# Docker mode uses user-managed container

# -------------------------
# Defaults (Docker only)
# -------------------------

: "${MONGO_DATA_DIR:=$HOME/.local/share/mongo}"
: "${MONGO_LOG_DIR:=$HOME/.local/state/mongo}"
: "${MONGO_CONTAINER:=mongo-local}"
: "${MONGO_IMAGE:=mongo:6}"
: "${MONGO_PORT:=27017}" # Docker ONLY

# -------------------------
# Internals
# -------------------------

_mongo.shell_cmd() {
  if command -v mongosh >/dev/null 2>&1; then
    echo "mongosh"
  else
    echo "mongo"
  fi
}

_mongo.ensure_dirs() {
  mkdir -p "$MONGO_DATA_DIR" "$MONGO_LOG_DIR"
}

_mongo.require_sudo() {
  sudo -n true 2>/dev/null || sudo -v || return 1
}

# -------------------------
# Local mongod (system service)
# Uses /etc/mongod.conf
# Data: /var/lib/mongodb
# Logs: /var/log/mongodb OR journalctl
# -------------------------

mongo.local.start() {
  _mongo.require_sudo || return 1
  echo "Starting mongod (system service)..."
  sudo service mongod start
}

mongo.local.stop() {
  _mongo.require_sudo || return 1
  echo "Stopping mongod (system service)..."
  sudo service mongod stop
}

mongo.local.restart() {
  _mongo.require_sudo || return 1
  echo "Restarting mongod (system service)..."
  sudo service mongod restart
}

mongo.local.status() {
  _mongo.require_sudo || return 1
  sudo service mongod status
}

mongo.local.shell() {
  local shell_cmd
  shell_cmd=$(_mongo.shell_cmd)
  command "$shell_cmd"
}

mongo.local.logs() {
  _mongo.require_sudo || return 1

  if command -v journalctl >/dev/null 2>&1; then
    sudo journalctl -u mongod -f
  elif [[ -f /var/log/mongodb/mongod.log ]]; then
    sudo tail -f /var/log/mongodb/mongod.log
  else
    echo "No MongoDB logs found"
    return 1
  fi
}

mongo.local.backup() {
  local out_dir="${1:-mongo-backup}"
  mongodump --out "$out_dir"
  echo "Backup written to $out_dir"
}

mongo.local.restore() {
  local in_dir="${1:-mongo-backup}"
  [[ -d "$in_dir" ]] || { echo "Backup dir not found: $in_dir"; return 1; }
  mongorestore "$in_dir"
}

mongo.local.config() {
  _mongo.require_sudo || return 1
  echo "/etc/mongod.conf"
  sudo sed -n '1,200p' /etc/mongod.conf
}

# -------------------------
# Windows → WSL connection helper
# -------------------------

mongo.win.uri() {
  local ip
  ip=$(ip route | awk '/default/ {print $3}')
  echo "mongodb://${ip}:27017"
}

# -------------------------
# Docker container
# -------------------------

mongo.docker.start() {
  if docker ps --format '{{.Names}}' | grep -q "^${MONGO_CONTAINER}$"; then
    echo "Container already running: $MONGO_CONTAINER"
    return 0
  fi

  if docker ps -a --format '{{.Names}}' | grep -q "^${MONGO_CONTAINER}$"; then
    docker start "$MONGO_CONTAINER"
    return 0
  fi

  _mongo.ensure_dirs
  docker run -d \
    --name "$MONGO_CONTAINER" \
    -p "${MONGO_PORT}:27017" \
    -v "$MONGO_DATA_DIR:/data/db" \
    "$MONGO_IMAGE"
}

mongo.docker.stop() {
  docker stop "$MONGO_CONTAINER"
}

mongo.docker.rm() {
  docker rm -f "$MONGO_CONTAINER"
}

mongo.docker.shell() {
  docker exec -it "$MONGO_CONTAINER" mongosh
}

mongo.docker.logs() {
  docker logs -f "$MONGO_CONTAINER"
}

# -------------------------
# Unified status
# -------------------------

mongo.status() {
  local local_status="stopped"
  local docker_status="stopped"

  if sudo service mongod status >/dev/null 2>&1; then
    local_status="running"
  fi

  docker ps --format '{{.Names}}' 2>/dev/null \
    | grep -q "^${MONGO_CONTAINER}$" \
    && docker_status="running"

  echo "MongoDB local (service): $local_status"
  echo "MongoDB docker ($MONGO_CONTAINER): $docker_status"
}

# -------------------------
# Help
# -------------------------

mongo.help() {
  cat <<'EOF'

mongo — MongoDB helpers

LOCAL (system service)
  mongo.local.start           Start mongod
  mongo.local.stop            Stop mongod
  mongo.local.restart         Restart mongod
  mongo.local.status          Service status
  mongo.local.shell           Connect with mongosh/mongo
  mongo.local.logs            Tail mongod logs
  mongo.local.backup [dir]    mongodump (default: mongo-backup)
  mongo.local.restore [dir]   mongorestore
  mongo.local.config          View /etc/mongod.conf

DOCKER
  mongo.docker.start          Start container (create if needed)
  mongo.docker.stop           Stop container
  mongo.docker.rm             Remove container
  mongo.docker.shell          Open mongosh in container
  mongo.docker.logs           Tail container logs

STATUS
  mongo.status                Show local + docker status

NOTES
  - Local MongoDB uses /etc/mongod.conf
  - MONGO_PORT applies ONLY to docker mode

EOF
}
