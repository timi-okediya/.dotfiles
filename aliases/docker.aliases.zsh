# =====================
# Docker base
# =====================
alias d='docker'
alias di='docker images'
alias dp='docker ps'
alias dpa='docker ps -a'
alias dv='docker volume ls'
alias dn='docker network ls'

# =====================
# Containers
# =====================
alias dstart='docker start'
alias dstop='docker stop'
alias drestart='docker restart'
alias drm='docker rm'
alias drmf='docker rm -f'

# =====================
# Images
# =====================
alias dbuild='docker build'
alias dpull='docker pull'
alias dpush='docker push'
alias drmi='docker rmi'
alias drmif='docker rmi -f'

# =====================
# Logs / Inspect
# =====================
alias dlogs='docker logs'
alias dlogsf='docker logs -f'
alias dinspect='docker inspect'

# =====================
# Docker Compose (cheat-sheet aligned)
# =====================
alias dc='docker compose'
alias dcu='docker compose up'
alias dcud='docker compose up -d'
alias dcd='docker compose down'
alias dcb='docker compose build'
alias dcl='docker compose logs'
alias dclf='docker compose logs -f'
alias dcp='docker compose ps'
