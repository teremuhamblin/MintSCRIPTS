#!/usr/bin/env bash
# =====================================================================
#  MintSCRIPTS — Gaming Pack
# =====================================================================

set -euo pipefail
IFS=$'\n\t'

C_RESET="\e[0m"; C_GREEN="\e[32m"; C_YELLOW="\e[33m"; C_RED="\e[31m"

if [[ $EUID -ne 0 ]]; then
  printf "%s[ERREUR] Exécuter en root.%s\n" "$C_RED" "$C_RESET"; exit 1
fi

LOG_DIR="/var/log/mintscripts"
LOG_FILE="$LOG_DIR/gaming-pack.log"
mkdir -p "$LOG_DIR"; touch "$LOG_FILE"

log(){ printf "%s[GAMING] %s%s\n" "$C_GREEN" "$1" "$C_RESET" | tee -a "$LOG_FILE"; }
warn(){ printf "%s[WARN] %s%s\n" "$C_YELLOW" "$1" "$C_RESET" | tee -a "$LOG_FILE"; }

log "Mise à jour des dépôts..."
apt update -y

log "Installation pilotes & outils graphiques..."
apt install -y mesa-utils vulkan-tools || warn "Outils Mesa/Vulkan partiels."

log "Installation Steam..."
apt install -y steam || warn "Steam non installé (dépôt)."

log "Installation Wine & outils..."
apt install -y wine winetricks || warn "Wine non installé."

log "Installation Lutris..."
apt install -y lutris || warn "Lutris non installé."

log "Optimisations sysctl gaming..."
cat >/etc/sysctl.d/95-mintscripts-gaming.conf <<EOF
vm.swappiness = 10
vm.dirty_ratio = 10
vm.dirty_background_ratio = 5
EOF
sysctl --system

log "Gaming Pack installé."
