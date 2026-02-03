# venv.fn.zsh

venv.init() {
  local type="$1"

  # ---- validation ----
  if [[ -z "$type" ]]; then
    echo "Usage: venv.init <pipenv|venv>"
    return 1
  fi

  if [[ "$type" != "pipenv" && "$type" != "venv" ]]; then
    echo "Virtual environment type must be 'pipenv' or 'venv'"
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
    echo "Usage: venv.rebuild <pipenv|venv>"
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
  venv.init <pipenv|venv>      Create a virtual environment
  venv.start                   Activate .venv or enter pipenv shell
  venv.rebuild <pipenv|venv>   Destroy and recreate environment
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

INFO
  venv.help                    Show this help

EOF
}
