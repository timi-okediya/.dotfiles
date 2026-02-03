# mongodb.fn.zsh

# Defaults (override in your shell if desired)
: "${MONGO_DATA_DIR:=$HOME/.local/share/mongo}"
: "${MONGO_LOG_DIR:=$HOME/.local/state/mongo}"
: "${MONGO_LOG_FILE:=$MONGO_LOG_DIR/mongod.log}"
: "${MONGO_PORT:=27017}"
: "${MONGO_BIND:=0.0.0.0}"
: "${MONGO_CONTAINER:=mongo-local}"
: "${MONGO_IMAGE:=mongo:6}"
: "${MONGO_AUTH:=false}"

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

# -------------------------
# Local mongod
# -------------------------

mongo.local.start() {
  _mongo.ensure_dirs

  if pgrep -x mongod >/dev/null 2>&1; then
    echo "mongod already running"
    return 0
  fi

  mongod \
    --dbpath "$MONGO_DATA_DIR" \
    --logpath "$MONGO_LOG_FILE" \
    # --bind_ip "$MONGO_BIND" \
    --bind_ip_all \
    --port "$MONGO_PORT" \
    --fork
}

mongo.local.stop() {
  if ! pgrep -x mongod >/dev/null 2>&1; then
    echo "mongod not running"
    return 0
  fi

  mongod --dbpath "$MONGO_DATA_DIR" --shutdown
}

mongo.local.status() {
  if pgrep -x mongod >/dev/null 2>&1; then
    echo "mongod running on ${MONGO_BIND}:${MONGO_PORT}"
  else
    echo "mongod not running"
  fi
}

mongo.local.shell() {
  local shell_cmd
  shell_cmd=$(_mongo.shell_cmd)
  command "$shell_cmd" --host 127.0.0.1 --port "$MONGO_PORT"
}

mongo.local.logs() {
  [[ -f "$MONGO_LOG_FILE" ]] || { echo "No log file at $MONGO_LOG_FILE"; return 1; }
  tail -f "$MONGO_LOG_FILE"
}

mongo.local.backup() {
  local out_dir="${1:-mongo-backup}"
  mongodump --host "$MONGO_BIND" --port "$MONGO_PORT" --out "$out_dir"
  echo "Backup written to $out_dir"
}

mongo.local.restore() {
  local in_dir="${1:-mongo-backup}"
  [[ -d "$in_dir" ]] || { echo "Backup dir not found: $in_dir"; return 1; }
  mongorestore --host "$MONGO_BIND" --port "$MONGO_PORT" "$in_dir"
}

mongo.local.restart() {
  mongo.local.stop
  sleep 1
  mongo.local.start
}


mongo.win.uri() {
  local ip
  ip=$(ip route | awk '/default/ {print $3}')
  echo "mongodb://${ip}:${MONGO_PORT}"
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
# Status
# -------------------------

mongo.status() {
  local local_status="stopped"
  local docker_status="stopped"

  pgrep -x mongod >/dev/null 2>&1 && local_status="running"
  docker ps --format '{{.Names}}' 2>/dev/null | grep -q "^${MONGO_CONTAINER}$" && docker_status="running"

  echo "MongoDB local: $local_status"
  echo "MongoDB docker ($MONGO_CONTAINER): $docker_status"
}

# -------------------------
# Help
# -------------------------

mongo.help() {
  cat <<'EOF'

mongo — MongoDB helpers

LOCAL
  mongo.local.start           Start local mongod
  mongo.local.stop            Stop local mongod
  mongo.local.status          Show local mongod status
  mongo.local.shell           Connect with mongosh/mongo
  mongo.local.logs            Tail mongod log
  mongo.local.backup [dir]    mongodump to dir (default: mongo-backup)
  mongo.local.restore [dir]   mongorestore from dir

DOCKER
  mongo.docker.start          Start container (create if needed)
  mongo.docker.stop           Stop container
  mongo.docker.rm             Remove container
  mongo.docker.shell          Open mongosh in container
  mongo.docker.logs           Tail container logs

STATUS
  mongo.status                Show local + docker status

ENV VARS
  MONGO_DATA_DIR, MONGO_LOG_DIR, MONGO_LOG_FILE
  MONGO_PORT, MONGO_BIND, MONGO_CONTAINER, MONGO_IMAGE

EOF
}
