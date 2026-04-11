#!/usr/bin/env bash
# =====================================================================
#  MintSCRIPTS — Dev Pack (Environnement Développeur)
# =====================================================================

set -euo pipefail
IFS=$'\n\t'

C_RESET="\e[0m"; C_GREEN="\e[32m"; C_YELLOW="\e[33m"; C_RED="\e[31m"

if [[ $EUID -ne 0 ]]; then
  printf "%s[ERREUR] Exécuter en root.%s\n" "$C_RED" "$C_RESET"; exit 1
fi

LOG_DIR="/var/log/mintscripts"
LOG_FILE="$LOG_DIR/dev-pack.log"
mkdir -p "$LOG_DIR"; touch "$LOG_FILE"

log(){ printf "%s[DEV] %s%s\n" "$C_GREEN" "$1" "$C_RESET" | tee -a "$LOG_FILE"; }
warn(){ printf "%s[WARN] %s%s\n" "$C_YELLOW" "$1" "$C_RESET" | tee -a "$LOG_FILE"; }

log "Mise à jour des dépôts..."
apt update -y

log "Installation outils de base..."
apt install -y git curl wget build-essential cmake pkg-config

log "Installation Python..."
apt install -y python3 python3-pip python3-venv

log "Installation Node.js (via dépôt officiel)..."
apt install -y nodejs npm || warn "NodeJS via dépôt Mint. Pour plus récent, utiliser nvm."

log "Installation Docker & outils..."
apt install -y docker.io docker-compose || warn "Docker non installé (dépôt)."

log "Ajout utilisateur courant au groupe docker (si variable SUDO_USER)..."
if [[ -n "${SUDO_USER-}" ]]; then
  usermod -aG docker "$SUDO_USER" || warn "Impossible d'ajouter $SUDO_USER au groupe docker."
fi

log "Installation outils CLI modernes..."
apt install -y ripgrep fd-find jq httpie

log "Dev Pack installé."
