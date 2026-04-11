#!/usr/bin/env bash
# =====================================================================
#  MintSCRIPTS — Network Pack (Réseau avancé)
# =====================================================================

set -euo pipefail
IFS=$'\n\t'

C_RESET="\e[0m"; C_GREEN="\e[32m"; C_YELLOW="\e[33m"; C_RED="\e[31m"

if [[ $EUID -ne 0 ]]; then
  printf "%s[ERREUR] Exécuter en root.%s\n" "$C_RED" "$C_RESET"; exit 1
fi

LOG_DIR="/var/log/mintscripts"
LOG_FILE="$LOG_DIR/network-pack.log"
mkdir -p "$LOG_DIR"; touch "$LOG_FILE"

log(){ printf "%s[NET] %s%s\n" "$C_GREEN" "$1" "$C_RESET" | tee -a "$LOG_FILE"; }
warn(){ printf "%s[WARN] %s%s\n" "$C_YELLOW" "$1" "$C_RESET" | tee -a "$LOG_FILE"; }

log "Mise à jour des dépôts..."
apt update -y

log "Installation outils réseau..."
apt install -y \
  traceroute \
  iperf3 \
  dnsutils \
  tcpdump \
  nmap \
  net-tools \
  mtr-tiny \
  whois

log "Configuration de base DNS utils..."
# rien de destructif ici, juste outils

log "Network Pack installé."
