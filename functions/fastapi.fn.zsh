# fastapi.fn.zsh

# Defaults (override in your shell if desired)
: "${FASTAPI_APP:=main:app}"
: "${FASTAPI_HOST:=127.0.0.1}"
: "${FASTAPI_PORT:=8000}"
: "${FASTAPI_BIND:=0.0.0.0:8000}"
: "${FASTAPI_WORKERS:=2}"

_fa.python() {
  if command -v python3 >/dev/null 2>&1; then
    echo "python3"
  else
    echo "python"
  fi
}

_fa.exec() {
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

fastapi.run() {
  local app="${1:-$FASTAPI_APP}"
  local host="${2:-$FASTAPI_HOST}"
  local port="${3:-$FASTAPI_PORT}"
  _fa.exec "$(_fa.python)" -m uvicorn "$app" --host "$host" --port "$port"
}

fastapi.dev() {
  local app="${1:-$FASTAPI_APP}"
  local host="${2:-$FASTAPI_HOST}"
  local port="${3:-$FASTAPI_PORT}"
  _fa.exec "$(_fa.python)" -m uvicorn "$app" --host "$host" --port "$port" --reload
}

fastapi.prod() {
  local app="${1:-$FASTAPI_APP}"
  _fa.exec gunicorn -k uvicorn.workers.UvicornWorker -w "$FASTAPI_WORKERS" -b "$FASTAPI_BIND" "$app"
}

# -------------------------
# Help
# -------------------------

fastapi.help() {
  cat <<'EOF'

fastapi — FastAPI helpers

SERVER
  fastapi.run [app] [host] [port]   Run uvicorn (no reload)
  fastapi.dev [app] [host] [port]   Run uvicorn with reload
  fastapi.prod [app]                Run gunicorn + uvicorn workers

ENV VARS
  FASTAPI_APP, FASTAPI_HOST, FASTAPI_PORT
  FASTAPI_BIND, FASTAPI_WORKERS

EOF
}
