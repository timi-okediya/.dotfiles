# =====================
# Listing
# =====================
d.ps() {
  docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"
}

d.psa()       { docker ps -a; }
d.images()    { docker images; }
d.volumes()   { docker volume ls; }
d.networks()  { docker network ls; }

# =====================
# Containers
# =====================
d.start()     { docker start "$@"; }
d.stop()      { docker stop "$@"; }
d.restart()   { docker restart "$@"; }
d.rm()        { docker rm "$@"; }

d.stop-all()  { docker stop $(docker ps -q); }
d.rm-all()    { docker rm $(docker ps -aq); }

d.exec() {
  docker exec -it "$1" "${2:-/bin/bash}"
}

d.run() {
  docker run -it --rm "$@"
}

# =====================
# Logs / Inspect
# =====================
d.logs()      { docker logs "$@"; }
d.logs.f()    { docker logs -f "$@"; }
d.inspect()   { docker inspect "$@"; }

d.ip() {
  docker inspect -f '{{range.NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$1"
}

d.stats() {
  docker stats --no-stream
}

# =====================
# Images
# =====================
d.build()     { docker build "$@"; }
d.pull()      { docker pull "$@"; }
d.push()      { docker push "$@"; }
d.rmi()       { docker rmi "$@"; }
d.rmi.f()     { docker rmi -f "$@"; }

d.img-clean() {
  docker image prune -f
}

d.nuke() {
  docker system prune -a --volumes
}

# =====================
# Docker Compose
# =====================
dc.up()      { docker compose up "$@"; }
dc.up.d()    { docker compose up -d "$@"; }
dc.down()    { docker compose down; }
dc.build()   { docker compose build "$@"; }
dc.logs()    { docker compose logs "$@"; }
dc.logs.f()  { docker compose logs -f "$@"; }
dc.ps()      { docker compose ps; }


d.help() {
  cat <<'EOF'

d — Docker helpers

LISTING
  d.ps              Pretty running containers
  d.psa             All containers
  d.images          List images
  d.volumes         List volumes
  d.networks        List networks

CONTAINERS
  d.start <c>
  d.stop <c>
  d.restart <c>
  d.rm <c>
  d.stop-all
  d.rm-all
  d.exec <c> [sh]
  d.run <args>

LOGS / INSPECT
  d.logs <c>
  d.logs.f <c>
  d.inspect <c>
  d.ip <c>
  d.stats

IMAGES
  d.build
  d.pull
  d.push
  d.rmi
  d.rmi.f
  d.img-clean
  d.nuke          (destructive)

COMPOSE
  dc.up
  dc.up.d
  dc.down
  dc.build
  dc.logs
  dc.logs.f
  dc.ps

HELP
  d.help

EOF
}
