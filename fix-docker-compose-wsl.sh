#!/usr/bin/env bash
# fix-docker-compose-wsl.sh
# Purpose  : Install Docker Engine + Docker Compose v2 inside WSL 2
# Usage    : bash fix-docker-compose-wsl.sh [--no-usermod]
# Options  :
#   --no-usermod  Skip adding current user to docker group (will require sudo for docker commands)
#───────────────────────────────────────────────────────────────────────────────
set -euo pipefail

#─── CLI parsing ──────────────────────────────────────────────────────────────
SKIP_USERMOD=false
while [[ $# -gt 0 ]]; do
  case $1 in
    --no-usermod) SKIP_USERMOD=true ;;
    -h|--help)
      grep -E '^#( |$)' "$0" | sed -E 's/^# ?//' ; exit 0 ;;
    *) echo "Unknown option: $1" ; exit 1 ;;
  esac
  shift || true
done

log()   { printf '\n\033[1;32m%s\033[0m\n' "$*" ; }
warn()  { printf '\033[1;33m⚠️  %s\033[0m\n' "$*" ; }
error() { printf '\033[1;31m❌ %s\033[0m\n' "$*" ; exit 1 ; }

#─── OS check ─────────────────────────────────────────────────────────────────
if ! command -v lsb_release >/dev/null 2>&1; then
  error "lsb_release not found. This script is designed for Ubuntu/Debian."
fi

OS_ID=$(lsb_release -si | tr '[:upper:]' '[:lower:]')
if [[ ! "$OS_ID" =~ ^(ubuntu|debian)$ ]]; then
  error "Unsupported OS: $OS_ID. This script supports Ubuntu/Debian only."
fi

#─── WSL detection (optional) ────────────────────────────────────────────────
if [[ -f /proc/version ]] && ! grep -qi microsoft /proc/version; then
  warn "This does not look like WSL. The script will continue, but it's optimised for WSL 2."
fi

#─── Pre‑cleanup ──────────────────────────────────────────────────────────────
log "🧹 Removing conflicting packages…"
CONFLICTING_PKGS=( docker.io docker-doc docker-compose podman-docker containerd runc )
for pkg in "${CONFLICTING_PKGS[@]}"; do
  sudo apt-get remove -y "$pkg" 2>/dev/null || true
done

#─── System update ────────────────────────────────────────────────────────────
log "📦 Updating package index…"
sudo apt-get update -qq

#─── Install prerequisites ────────────────────────────────────────────────────
log "🔧 Installing prerequisites…"
PREREQ_PKGS=( ca-certificates curl gnupg lsb-release apt-transport-https software-properties-common )
sudo apt-get install -y --no-install-recommends "${PREREQ_PKGS[@]}"

#─── Add Docker GPG key ───────────────────────────────────────────────────────
log "🔑 Adding Docker GPG key…"
sudo install -m 0755 -d /etc/apt/keyrings
sudo rm -f /etc/apt/keyrings/docker.gpg
curl -fsSL "https://download.docker.com/linux/$OS_ID/gpg" \
  | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg

#─── Add Docker repo ──────────────────────────────────────────────────────────
log "📋 Adding Docker repository…"
CODENAME=$(lsb_release -cs)

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
  https://download.docker.com/linux/$OS_ID $CODENAME stable" \
  | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

#─── Install Docker Engine + Compose v2 ───────────────────────────────────────
log "🐳 Installing Docker Engine + Compose v2…"
sudo apt-get update -qq
DOCKER_PKGS=( docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin )
sudo apt-get install -y "${DOCKER_PKGS[@]}"

#─── Enable & start service ───────────────────────────────────────────────────
log "🚀 Enabling and starting Docker service…"
sudo systemctl enable --now docker

#─── Add user to group ────────────────────────────────────────────────────────
if [[ "$SKIP_USERMOD" == "false" ]]; then
  log "👤 Adding $(whoami) to docker group…"
  sudo usermod -aG docker "$(whoami)"
  warn "You must restart WSL (wsl --shutdown) or log out/in for group changes to apply."
fi

#─── Verification ─────────────────────────────────────────────────────────────
log "✅ Verifying installation…"
if sudo docker run --rm hello-world >/dev/null 2>&1; then
  echo "✔️  Docker Engine: $(docker --version)"
else
  error "Docker Engine test failed."
fi

if docker compose version >/dev/null 2>&1; then
  echo "✔️  Docker Compose v2: $(docker compose version --short)"
else
  error "Docker Compose v2 test failed."
fi

#─── Finish ───────────────────────────────────────────────────────────────────
log "🎉 SUCCESS!"
cat <<'NOTE'
📝 Next steps:
1. Run 'wsl --shutdown' from Windows PowerShell, then reopen your distro.
2. Test without sudo: 'docker run hello-world'
3. Use 'docker compose' (space) instead of 'docker-compose' (hyphen).
📖 Docs: https://docs.docker.com/engine/install/
NOTE