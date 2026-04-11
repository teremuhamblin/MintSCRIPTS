#!/usr/bin/env bash
# =====================================================================
#  MintSCRIPTS — Installateur global
# =====================================================================

set -euo pipefail
IFS=$'\n\t'

C_RESET="\e[0m"; C_GREEN="\e[32m"; C_YELLOW="\e[33m"; C_RED="\e[31m"

if [[ $EUID -ne 0 ]]; then
  printf "%s[ERREUR] Exécuter en root.%s\n" "$C_RED" "$C_RESET"; exit 1
fi

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

LOG_DIR="/var/log/mintscripts"
LOG_FILE="$LOG_DIR/install.log"
mkdir -p "$LOG_DIR"; touch "$LOG_FILE"

log(){ printf "%s[INSTALL] %s%s\n" "$C_GREEN" "$1" "$C_RESET" | tee -a "$LOG_FILE"; }
warn(){ printf "%s[WARN] %s%s\n" "$C_YELLOW" "$1" "$C_RESET" | tee -a "$LOG_FILE"; }

usage() {
  cat <<EOF
Usage : sudo ./install.sh [option]

Options :
  --all           Installe tous les packs MintSCRIPTS
  --techsys       Pack technique & système
  --dev           Pack développeur
  --gaming        Pack gaming
  --network       Pack réseau
  --graphic       Pack graphique
  --ultimate      Meta-pack (enchaîne tout)
EOF
}

run_script() {
  local script="$1"
  if [[ -x "$BASE_DIR/$script" ]]; then
    log "Exécution de $script..."
    "$BASE_DIR/$script"
  else
    warn "Script $script introuvable ou non exécutable."
  fi
}

case "${1-}" in
  --all)
    run_script "techsys-pack.sh"
    run_script "dev-pack.sh"
    run_script "gaming-pack.sh"
    run_script "network-pack.sh"
    run_script "graphic-pack.sh"
    ;;
  --techsys)  run_script "techsys-pack.sh" ;;
  --dev)      run_script "dev-pack.sh" ;;
  --gaming)   run_script "gaming-pack.sh" ;;
  --network)  run_script "network-pack.sh" ;;
  --graphic)  run_script "graphic-pack.sh" ;;
  --ultimate) run_script "ultimate-pack.sh" ;;
  *) usage ;;
esac
