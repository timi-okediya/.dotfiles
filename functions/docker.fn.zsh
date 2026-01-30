# =====================
# Exec into container
# =====================
d.ex() {
  docker exec -it "$1" "${2:-/bin/bash}"
}

# =====================
# Quick run (ephemeral)
# =====================
d.run() {
  docker run -it --rm "$@"
}

# =====================
# Pretty container list
# =====================
d.ps() {
  docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"
}

# =====================
# Stop all running containers
# =====================
d.stop-all() {
  docker stop $(docker ps -q)
}

# =====================
# Remove all containers
# =====================
d.rm-all() {
  docker rm $(docker ps -aq)
}

# =====================
# Clean dangling images
# =====================
d.img-clean() {
  docker image prune -f
}

# =====================
# Full system cleanup
# =====================
d.nuke() {
  docker system prune -a --volumes
}

# =====================
# Get container IP
# =====================
d.ip() {
  docker inspect -f '{{range.NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$1"
}

# =====================
# Resource stats
# =====================
d.stats() {
  docker stats --no-stream
}

# =====================
# Docker Help
# =====================
d.help() {
  cat <<'EOF'

Docker Zsh Helpers
────────────────────────────────

BASIC
  d           → docker
  di          → List images
  dp          → List running containers
  dpa         → List all containers
  dv          → List volumes
  dn          → List networks

CONTAINERS
  dstart      → Start container
  dstop       → Stop container
  drestart    → Restart container
  drm         → Remove container
  drmf        → Force remove container
  dex <c>     → Exec into container (default: bash)
  drun        → Run container (ephemeral, --rm)

IMAGES
  dbuild      → Build image
  dpull       → Pull image
  dpush       → Push image
  drmi        → Remove image
  drmif       → Force remove image
  dimg-clean  → Remove dangling images

LOGS / INSPECT
  dlogs       → Show container logs
  dlogsf      → Follow container logs
  dinspect    → Inspect container
  dip <c>     → Get container IP

LISTING / STATS
  dps         → Pretty container list
  dstats      → Resource usage (once)

BULK OPS
  dstop-all   → Stop all running containers
  drm-all     → Remove all containers
  dnuke       → Remove ALL docker data (destructive)

DOCKER COMPOSE
  dc          → docker compose
  dcu         → compose up
  dcud        → compose up -d
  dcd         → compose down
  dcb         → compose build
  dcl         → compose logs
  dclf        → compose logs -f
  dcp         → compose ps

HELP
  dhelp       → Show this help

────────────────────────────────
EOF
}
