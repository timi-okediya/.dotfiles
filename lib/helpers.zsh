# lib/helpers.zsh
command_exists() {
  command -v "$1" >/dev/null 2>&1
}

_find_js_root() {
  local dir="$PWD"

  while [[ "$dir" != "/" ]]; do
    if [[ -f "$dir/package.json" \
       || -f "$dir/pnpm-lock.yaml" \
       || -f "$dir/yarn.lock" \
       || -f "$dir/package-lock.json" ]]; then
      echo "$dir"
      return
    fi
    dir="${dir:h}"
  done

  return 1
}


_pm_detect() {
  local root
  root=$(_find_js_root) || { echo pnpm; return }

  # Respect packageManager field if present
  if command_exists jq && [[ -f "$root/package.json" ]]; then
    local pm
    pm=$(jq -r '.packageManager // empty' "$root/package.json" 2>/dev/null)
    [[ -n "$pm" ]] && echo "${pm%%@*}" && return
  fi

  [[ -f "$root/pnpm-lock.yaml" ]] && echo pnpm && return
  [[ -f "$root/yarn.lock" ]] && echo yarn && return
  [[ -f "$root/package-lock.json" ]] && echo npm && return

  echo pnpm
}
