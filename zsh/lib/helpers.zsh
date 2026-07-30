# -------------------------
# Generic helpers
# -------------------------

command_exists() {
  command -v "$1" >/dev/null 2>&1
}

# -------------------------
# JavaScript helpers
# -------------------------

_find_js_root() {
  local dir="$PWD"

  while [[ "$dir" != "/" ]]; do
    if [[ -f "$dir/package.json" \
       || -f "$dir/pnpm-lock.yaml" \
       || -f "$dir/yarn.lock" \
       || -f "$dir/package-lock.json" ]]; then
      echo "$dir"
      return 0
    fi
    dir="${dir:h}"
  done

  return 1
}

_pm_detect() {
  local root
  root=$(_find_js_root) || {
    echo pnpm
    return 0
  }

  if command_exists jq && [[ -f "$root/package.json" ]]; then
    local pm
    pm=$(jq -r '.packageManager // empty' "$root/package.json" 2>/dev/null)
    [[ -n "$pm" ]] && {
      echo "${pm%%@*}"
      return 0
    }
  fi

  [[ -f "$root/pnpm-lock.yaml" ]] && { echo pnpm; return 0; }
  [[ -f "$root/yarn.lock" ]] && { echo yarn; return 0; }
  [[ -f "$root/package-lock.json" ]] && { echo npm; return 0; }

  echo pnpm
}

# -------------------------
# Django helpers
# -------------------------

_dj.exec() {
  local cmd=("$@")
  local dir="$PWD"
  local python="${DJANGO_PYTHON:-python}"

  while [[ "$dir" != "/" && ! -f "$dir/manage.py" ]]; do
    dir="$(dirname "$dir")"
  done

  [[ ! -f "$dir/manage.py" ]] && {
    echo "manage.py not found"
    return 1
  }

  (
    cd "$dir" || exit 1
    "$python" manage.py "${cmd[@]}"
  )
}
