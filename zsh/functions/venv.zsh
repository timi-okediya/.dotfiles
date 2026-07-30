# venv.fn.zsh

venv.init() {
  local type="$1"

  # ---- validation ----
  if [[ -z "$type" ]]; then
    echo "Usage: venv.init <pipenv|uv|venv>"
    return 1
  fi

  if [[ "$type" != "pipenv" && "$type" != "uv" && "$type" != "venv" ]]; then
    echo "Virtual environment type must be 'pipenv', 'uv', or 'venv'"
    return 1
  fi

  echo "Creating virtual environment ($type)..."

  # ---- pipenv ----
  if [[ "$type" == "pipenv" ]]; then
    if ! command_exists pipenv; then
      echo "pipenv is not installed"
      return 1
    fi

    if [[ -f Pipfile ]]; then
      echo "Pipfile already exists — skipping creation"
    else
      pipenv install
    fi

    echo "Pipenv environment ready"
    return 0
  fi

  # ---- uv ----
  if [[ "$type" == "uv" ]]; then
    if ! command_exists uv; then
      echo "uv is not installed"
      return 1
    fi

    if [[ -d ".venv" ]]; then
      echo ".venv already exists — skipping creation"
    else
      uv venv .venv
      echo "Virtual environment created at .venv"
    fi

    echo "Activate with: source .venv/bin/activate"
    return 0
  fi

  # ---- venv ----
  if [[ "$type" == "venv" ]]; then
    if ! command_exists python3 && ! command_exists python; then
      echo "Python is not installed"
      return 1
    fi

    if [[ -d ".venv" ]]; then
      echo ".venv already exists — skipping creation"
    else
      python3 -m venv .venv || python -m venv .venv
      echo "Virtual environment created at .venv"
    fi

    echo "Activate with: source .venv/bin/activate"
    return 0
  fi
}

venv.start() {
  [[ -n "$VIRTUAL_ENV" ]] && return

  if [[ -d ".venv" ]]; then
    source .venv/bin/activate
    return
  fi

  if command -v pipenv >/dev/null 2>&1; then
    pipenv shell
    return
  fi

  echo "No virtual environment found (.venv or pipenv)"
  return 1
}


venv.stop() {
  command_exists deactivate || {
    echo "No active virtualenv"
    return 1
  }

  deactivate
  echo "Virtualenv deactivated"
}

# ---- uv package operations ----

_venv.uv.python() {
  if [[ -n "$VIRTUAL_ENV" ]]; then
    print -r -- "$VIRTUAL_ENV"
    return 0
  fi

  if [[ -d ".venv" ]]; then
    print -r -- ".venv"
    return 0
  fi

  echo "No virtual environment found (.venv or active environment)"
  return 1
}

_venv.uv.require() {
  command_exists uv || { echo "uv is not installed"; return 1; }
}

venv.uv.add() {
  _venv.uv.require || return 1
  local python
  python=$(_venv.uv.python) || return 1
  uv pip install --python "$python" "$@"
}

venv.uv.remove() {
  _venv.uv.require || return 1
  local python
  python=$(_venv.uv.python) || return 1
  uv pip uninstall --python "$python" "$@"
}

venv.uv.list() {
  _venv.uv.require || return 1
  local python
  python=$(_venv.uv.python) || return 1
  uv pip list --python "$python"
}

venv.uv.freeze() {
  _venv.uv.require || return 1
  local python
  python=$(_venv.uv.python) || return 1
  uv pip freeze --python "$python" > requirements.txt
  echo "requirements.txt created"
}

venv.uv.sync() {
  _venv.uv.require || return 1
  local requirements_file="${1:-requirements.txt}"
  local python
  python=$(_venv.uv.python) || return 1
  [[ -f "$requirements_file" ]] || { echo "Requirements file not found: $requirements_file"; return 1; }
  uv pip sync --python "$python" "$requirements_file"
}

venv.uv.check() {
  _venv.uv.require || return 1
  local python
  python=$(_venv.uv.python) || return 1
  uv pip check --python "$python"
}

venv.uv.graph() {
  _venv.uv.require || return 1
  local python
  python=$(_venv.uv.python) || return 1
  uv pip tree --python "$python"
}

venv.status() {
  [[ -n "$VIRTUAL_ENV" ]] && {
    echo "Active: $VIRTUAL_ENV"
    return
  }

  command_exists pipenv && pipenv --venv >/dev/null 2>&1 && {
    echo "Pipenv: $(pipenv --venv)"
    return
  }

  echo "No virtual environment active"
}

venv.destroy() {
  echo "This will delete .venv"

  rm -rf .venv
  echo ".venv removed"

  command_exists pipenv && pipenv --rm 2>/dev/null
}

venv.rebuild() {
  local type="$1"

  [[ -z "$type" ]] && {
    echo "Usage: venv.rebuild <pipenv|uv|venv>"
    return 1
  }

  venv.destroy
  venv.init "$type"
}

venv.add() {
  [[ -n "$VIRTUAL_ENV" ]] && pip install "$@" && return

  command_exists pipenv && pipenv install "$@" && return

  echo "No active environment"
}

venv.remove() {
  [[ -n "$VIRTUAL_ENV" ]] && pip uninstall "$@" && return

  command_exists pipenv && pipenv uninstall "$@" && return

  echo "No active environment"
}

venv.freeze() {
  [[ -n "$VIRTUAL_ENV" ]] && pip freeze > requirements.txt && {
    echo "requirements.txt created"
    return
  }

  command_exists pipenv && pipenv lock -r > requirements.txt && {
    echo "requirements.txt created from Pipenv"
    return
  }

  echo "No environment found"
}

venv.graph() {
  command_exists pipenv && pipenv graph && return
  echo "Dependency graph only available for pipenv"
}

venv.check() {
  command_exists pipenv && pipenv check && return
  echo "Security check only available for pipenv"
}

venv.list() {
  [[ -n "$VIRTUAL_ENV" ]] && {
    pip list
    return
  }

  command_exists pipenv && {
    pipenv run pip list
    return
  }

  pip list
}

venv.outdated() {
  command_exists pipenv || { echo "pipenv not found"; return 1; }
  pipenv update --outdated
}

venv.from.requirements() {
  command_exists pipenv || { echo "pipenv not found"; return 1; }
  [[ -f requirements.txt ]] || {
    echo "requirements.txt not found"
    return 1
  }

  pipenv install -r requirements.txt
}

venv.export.requirements() {
  command_exists pipenv || { echo "pipenv not found"; return 1; }
  pipenv requirements --dev > requirements.txt
  echo "requirements.txt exported"
}

venv.audit() {
  command_exists pipenv && {
    pipenv check
    return
  }

  command_exists pip-audit && {
    pip-audit
    return
  }

  echo "No security audit tool available"
}


venv.help() {
  cat <<'EOF'

venv — Virtual environment helpers

INIT / LIFECYCLE
  venv.init <pipenv|uv|venv>   Create a virtual environment
  venv.start                   Activate .venv or enter pipenv shell
  venv.rebuild <pipenv|uv|venv> Destroy and recreate environment
  venv.destroy                 Remove .venv / pipenv environment
  venv.stop                    Deactivate active virtualenv
  venv.status                  Show active environment

PACKAGE MANAGEMENT
  venv.add <pkg...>            Install package(s)
  venv.remove <pkg...>         Uninstall package(s)
  venv.list                    List installed packages
  venv.freeze                  Export requirements.txt
  venv.from.requirements       Install from requirements.txt
  venv.export.requirements     Export locked requirements.txt

PIPENV-ONLY
  venv.graph                   Show dependency graph
  venv.check                   Run security check
  venv.outdated                List outdated dependencies

SECURITY / AUDIT
  venv.audit                   Run pipenv check or pip-audit

UV
  venv.uv.add <pkg...>         Install package(s) with uv
  venv.uv.remove <pkg...>      Uninstall package(s) with uv
  venv.uv.list                 List packages with uv
  venv.uv.freeze               Export requirements.txt with uv
  venv.uv.sync [file]          Sync environment from requirements.txt
  venv.uv.check                Check installed package compatibility
  venv.uv.graph                Show dependency tree with uv

INFO
  venv.help                    Show this help

EOF
}
