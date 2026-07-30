# mysql.fn.zsh

# Defaults (override in your shell if desired)
: "${MYSQL_HOST:=127.0.0.1}"
: "${MYSQL_PORT:=3306}"
: "${MYSQL_USER:=root}"
: "${MYSQL_DB:=mysql}"
: "${MYSQL_CONTAINER:=mysql-local}"
: "${MYSQL_IMAGE:=mysql:8}"
: "${MYSQL_DATA_DIR:=$HOME/.local/share/mysql}"

_mysql.exec() {
  command -v mysql >/dev/null 2>&1 || { echo "mysql client not found"; return 1; }
  mysql -h "$MYSQL_HOST" -P "$MYSQL_PORT" -u "$MYSQL_USER" "$@"
}

# -------------------------
# Local client helpers
# -------------------------

mysql.local.shell() {
  _mysql.exec "$MYSQL_DB"
}

mysql.local.ping() {
  _mysql.exec -e "SELECT 1;"
}

mysql.local.start() {
  sudo service mysql start
}

mysql.local.stop() {
  sudo service mysql stop
}

mysql.local.sec_installation() {
  sudo mysql_secure_installation
}

mysql.local.restart() {
  sudo service mysql restart
}

mysql.local.status() {
  sudo service mysql status
}

mysql.local.logs() {
  sudo tail -f /var/log/mysql/error.log
}

# -------------------------
# Docker container
# -------------------------

mysql.docker.start() {
  if docker ps --format '{{.Names}}' | grep -q "^${MYSQL_CONTAINER}$"; then
    echo "Container already running: $MYSQL_CONTAINER"
    return 0
  fi

  if docker ps -a --format '{{.Names}}' | grep -q "^${MYSQL_CONTAINER}$"; then
    docker start "$MYSQL_CONTAINER"
    return 0
  fi

  mkdir -p "$MYSQL_DATA_DIR"
  docker run -d \
    --name "$MYSQL_CONTAINER" \
    -p "${MYSQL_PORT}:3306" \
    -e MYSQL_ROOT_PASSWORD="${MYSQL_ROOT_PASSWORD:-root}" \
    -v "$MYSQL_DATA_DIR:/var/lib/mysql" \
    "$MYSQL_IMAGE"
}

mysql.docker.stop() {
  docker stop "$MYSQL_CONTAINER"
}

mysql.docker.rm() {
  docker rm -f "$MYSQL_CONTAINER"
}

mysql.docker.logs() {
  docker logs -f "$MYSQL_CONTAINER"
}

mysql.docker.shell() {
  docker exec -it "$MYSQL_CONTAINER" mysql -uroot -p"${MYSQL_ROOT_PASSWORD:-root}"
}

# -------------------------
# Status
# -------------------------

mysql.status() {
  local local_status="unknown"
  local docker_status="stopped"

  if command -v mysqladmin >/dev/null 2>&1; then
    mysqladmin -h "$MYSQL_HOST" -P "$MYSQL_PORT" -u "$MYSQL_USER" ping >/dev/null 2>&1 \
      && local_status="running" || local_status="stopped"
  else
    local_status="mysqladmin not found"
  fi

  docker ps --format '{{.Names}}' 2>/dev/null | grep -q "^${MYSQL_CONTAINER}$" && docker_status="running"

  echo "MySQL local: $local_status"
  echo "MySQL docker ($MYSQL_CONTAINER): $docker_status"
}

# -------------------------
# Help
# -------------------------

mysql.help() {
  cat <<'EOF'

mysql — MySQL helpers

LOCAL
  mysql.local.shell           Open mysql client (uses MYSQL_* vars)
  mysql.local.ping            Run a simple SELECT 1

DOCKER
  mysql.docker.start          Start container (create if needed)
  mysql.docker.stop           Stop container
  mysql.docker.rm             Remove container
  mysql.docker.logs           Tail container logs
  mysql.docker.shell          Open mysql client inside container

STATUS
  mysql.status                Show local + docker status

ENV VARS
  MYSQL_HOST, MYSQL_PORT, MYSQL_USER, MYSQL_DB
  MYSQL_CONTAINER, MYSQL_IMAGE, MYSQL_DATA_DIR
  MYSQL_ROOT_PASSWORD

EOF
}
