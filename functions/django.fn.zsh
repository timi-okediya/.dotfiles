# -------------------------
# Project bootstrap
# -------------------------

dj.init() {
  local project="$1"
  local app="$2"
  local exec_prefix="python"

  [[ -z "$project" ]] && {
    echo "Usage: dj.init <project_name> [app_name]"
    return 1
  }

  echo "Detecting Python environment..."

  if command -v pipenv >/dev/null && [[ -f Pipfile ]]; then
    echo "Using Pipenv (existing)"
    pipenv install django
    exec_prefix="pipenv run"

  elif [[ -n "$VIRTUAL_ENV" ]]; then
    echo "Using active venv"
    pip install django

  elif [[ -d ".venv" || -d "venv" ]]; then
    local venv_dir
    [[ -d ".venv" ]] && venv_dir=".venv" || venv_dir="venv"
    echo "Activating $venv_dir"
    source "$venv_dir/bin/activate"
    pip install django

  elif command -v pipenv >/dev/null; then
    echo "Creating Pipenv env"
    pipenv install django
    exec_prefix="pipenv run"

  else
    echo "Creating .venv"
    python3 -m venv .venv
    source .venv/bin/activate
    pip install django
  fi

  echo "Creating project: $project"
  $exec_prefix django-admin startproject "$project"
  cd "$project" || return 1

  [[ -n "$app" ]] && {
    echo "Creating app: $app"
    $exec_prefix python manage.py startapp "$app"
  }

  echo "Django ready"
}

# -------------------------
# Core commands
# -------------------------

dj.run()       { _dj.exec runserver "${1:-8000}"; }
dj.shell()     { _dj.exec shell; }
dj.admin()     { _dj.exec createsuperuser; }
dj.check()     { _dj.exec check; }

# -------------------------
# Migrations
# -------------------------

dj.mm()        { _dj.exec makemigrations; }
dj.migrate()   { _dj.exec migrate; }
dj.mg()        { dj.mm && dj.migrate; }

# -------------------------
# Testing / data
# -------------------------

dj.test()      { _dj.exec test "$@"; }
dj.dump()      { _dj.exec dumpdata "$@" > dump.json; }
dj.loaddump()  { _dj.exec loaddata dump.json; }

# -------------------------
# Utilities
# -------------------------

dj.apps() {
  _dj.exec showmigrations
}

dj.settings() {
  _dj.exec diffsettings
}

dj.env() {
  env | grep DJANGO
}

dj.logs() {
  tail -f logs/*.log
}

dj.clean() {
  find . -name "__pycache__" -type d -exec rm -rf {} +
  find . -name "*.pyc" -delete
}

dj.resetdb() {
  echo "This will wipe the database."
  read -q "REPLY?Continue? (y/N) "
  echo
  [[ ! "$REPLY" =~ ^[Yy]$ ]] && return 1

  rm -f db.sqlite3
  dj.migrate
}

dj.help() {
  echo "Available dj commands:"
  typeset -f | grep '^dj\.' | sed 's/().*//'
}

dj.flush() { _dj.exec flush --no-input; }
