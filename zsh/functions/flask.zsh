# flask.fn.zsh

# Defaults (override in your shell if desired)
: "${FLASK_APP:=app.py}"
: "${FLASK_HOST:=127.0.0.1}"
: "${FLASK_PORT:=5000}"
: "${FLASK_ENV:=development}"

_fl.python() {
  if command -v python3 >/dev/null 2>&1; then
    echo "python3"
  else
    echo "python"
  fi
}

_fl.exec() {
  if command -v pipenv >/dev/null 2>&1 && [[ -f Pipfile ]]; then
    pipenv run "$@"
    return
  fi

  if [[ -n "$VIRTUAL_ENV" ]]; then
    "$@"
    return
  fi

  if [[ -d ".venv" ]]; then
    source .venv/bin/activate
    "$@"
    return
  fi

  "$@"
}

# -------------------------
# Server commands
# -------------------------

flask.run() {
  local app="${1:-$FLASK_APP}"
  local host="${2:-$FLASK_HOST}"
  local port="${3:-$FLASK_PORT}"
  _fl.exec "$(_fl.python)" -m flask --app "$app" run --host "$host" --port "$port"
}

flask.dev() {
  local app="${1:-$FLASK_APP}"
  local host="${2:-$FLASK_HOST}"
  local port="${3:-$FLASK_PORT}"
  FLASK_ENV="$FLASK_ENV" _fl.exec "$(_fl.python)" -m flask --app "$app" run --host "$host" --port "$port" --debug
}

flask.shell() {
  local app="${1:-$FLASK_APP}"
  _fl.exec "$(_fl.python)" -m flask --app "$app" shell
}

# -------------------------
# Help
# -------------------------

flask.help() {
  cat <<'EOF'

flask — Flask helpers

SERVER
  flask.run [app] [host] [port]   Run flask server
  flask.dev [app] [host] [port]   Run flask with debug
  flask.shell [app]               Open flask shell

ENV VARS
  FLASK_APP, FLASK_HOST, FLASK_PORT, FLASK_ENV

EOF
}
