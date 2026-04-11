#!/usr/bin/env bash
# =====================================================================
#  MintSCRIPTS — Ultimate Pack (Meta-Pack)
# =====================================================================

set -euo pipefail
IFS=$'\n\t'

C_RESET="\e[0m"; C_GREEN="\e[32m"; C_YELLOW="\e[33m"; C_RED="\e[31m"

if [[ $EUID -ne 0 ]]; then
  printf "%s[ERREUR] Exécuter en root.%s\n" "$C_RED" "$C_RESET"; exit 1
fi

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

LOG_DIR="/var/log/mintscripts"
LOG_FILE="$LOG_DIR/ultimate-pack.log"
mkdir -p "$LOG_DIR"; touch "$LOG_FILE"

log(){ printf "%s[ULTIMATE] %s%s\n" "$C_GREEN" "$1" "$C_RESET" | tee -a "$LOG_FILE"; }
warn(){ printf "%s[WARN] %s%s\n" "$C_YELLOW" "$1" "$C_RESET" | tee -a "$LOG_FILE"; }

log "Lancement Ultimate Pack MintSCRIPTS..."

run_script() {
  local script="$1"
  if [[ -x "$BASE_DIR/$script" ]]; then
    log "Exécution de $script..."
    "$BASE_DIR/$script"
  else
    warn "Script $script introuvable ou non exécutable."
  fi
}

run_script "techsys-pack.sh"
run_script "dev-pack.sh"
run_script "gaming-pack.sh"
run_script "network-pack.sh"
run_script "graphic-pack.sh"

log "Ultimate Pack terminé."
