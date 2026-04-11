#!/usr/bin/env bash
# =====================================================================
#  MintSCRIPTS — OS MODE PRO (TUI System Control Center)
#  Version : 2.0
#  Compatibilité : Linux Mint 22 Cinnamon
#  Style : EBrigade OS V2 (fictif, immersif, éthique)
# =====================================================================

set -euo pipefail
IFS=$'\n\t'

# ===================== Couleurs =====================
C_RESET="\e[0m"
C_GREEN="\e[32m"
C_CYAN="\e[36m"
C_YELLOW="\e[33m"
C_RED="\e[31m"
C_DIM="\e[2m"

# ===================== Vérifications =====================
if [[ $EUID -ne 0 ]]; then
  printf "%s[ERREUR] Exécuter en root.%s\n" "$C_RED" "$C_RESET"
  exit 1
fi

# ===================== Logs =====================
LOG_DIR="/var/log/mintscripts"
LOG_FILE="$LOG_DIR/os-mode.log"
mkdir -p "$LOG_DIR"; touch "$LOG_FILE"

log(){ printf "%s[OS] %s%s\n" "$C_GREEN" "$1" "$C_RESET" | tee -a "$LOG_FILE"; }

# ===================== Détection TUI =====================
TUI_MODE="none"

if command -v whiptail >/dev/null 2>&1; then
  TUI_MODE="whiptail"
elif command -v dialog >/dev/null 2>&1; then
  TUI_MODE="dialog"
elif command -v fzf >/dev/null 2>&1; then
  TUI_MODE="fzf"
else
  TUI_MODE="basic"
fi

# ===================== Répertoire des scripts =====================
BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ===================== Bannière =====================
banner_os() {
  clear
  printf "%s" "$C_GREEN"
  cat <<'EOF'
   __  __ _       _   ____  _       _       
  |  \/  (_)_ __ (_) / ___|| |_ ___| |_ ___ 
  | |\/| | | '_ \| | \___ \| __/ _ \ __/ __|
  | |  | | | | | | |  ___) | ||  __/ |_\__ \
  |_|  |_|_|_| |_|_| |____/ \__\___|\__|___/
  
        MintSCRIPTS — OS MODE CONTROL CENTER (PRO)
EOF
  printf "%s\n" "$C_RESET"
}

# ===================== Helpers =====================
run_pack() {
  local script="$1"
  if [[ -x "$BASE_DIR/$script" ]]; then
    log "Exécution : $script"
    "$BASE_DIR/$script"
  else
    log "Script introuvable : $script"
    sleep 1
  fi
}

pause() {
  read -rp "Appuyez sur Entrée pour continuer..."
}

# ===================== Modules =====================

system_status() {
  clear
  echo -e "${C_CYAN}=== SYSTEM STATUS ===${C_RESET}"
  echo
  echo -e "${C_GREEN}Uptime:${C_RESET} $(uptime -p)"
  echo -e "${C_GREEN}Charge:${C_RESET} $(uptime | awk -F'load average:' '{print $2}')"
  echo
  echo -e "${C_GREEN}RAM:${C_RESET}"
  free -h
  echo
  echo -e "${C_GREEN}Disques (root):${C_RESET}"
  df -h /
  echo
  echo -e "${C_GREEN}Top 5 processus CPU:${C_RESET}"
  ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6
  echo
  pause
}

monitor_live() {
  clear
  log "Monitoring live..."
  if command -v btop >/dev/null 2>&1; then
    btop
  elif command -v htop >/dev/null 2>&1; then
    htop
  else
    top
  fi
}

view_logs() {
  clear
  echo -e "${C_CYAN}=== LOGS MintSCRIPTS ===${C_RESET}"
  echo
  if [[ -d "$LOG_DIR" ]]; then
    ls -1 "$LOG_DIR"
    echo
    read -rp "Nom du log à afficher (ou vide pour annuler) : " logname || true
    if [[ -n "${logname:-}" && -f "$LOG_DIR/$logname" ]]; then
      clear
      echo -e "${C_GREEN}Affichage : $logname${C_RESET}"
      echo
      ${PAGER:-less} "$LOG_DIR/$logname"
    fi
  else
    echo "Aucun log trouvé."
    pause
  fi
}

mode_alerte_rouge() {
  log "Activation du mode ALERTE ROUGE..."
  if [[ -x "$BASE_DIR/graphic-pack.sh" ]]; then
    "$BASE_DIR/graphic-pack.sh" --alerte-rouge
  else
    log "graphic-pack.sh introuvable."
  fi
  pause
}

mode_furtif() {
  log "Activation du mode FURTIF..."
  if [[ -x "$BASE_DIR/graphic-pack.sh" ]]; then
    "$BASE_DIR/graphic-pack.sh" --furtif
  else
    log "graphic-pack.sh introuvable."
  fi
  pause
}

# ===================== Menus selon TUI =====================

menu_whiptail() {
  while true; do
    banner_os
    CHOICE=$(
      whiptail --title "MintSCRIPTS OS MODE PRO" --menu "Centre de contrôle tactique" 22 78 12 \
      "1" "TechSys Pack (Technique & Système)" \
      "2" "Dev Pack (Développeur)" \
      "3" "Gaming Pack" \
      "4" "Network Pack" \
      "5" "Graphic Pack" \
      "6" "Cinnamon Ultimate" \
      "7" "Security Pack" \
      "8" "Ultimate Pack (Tout en un)" \
      "9" "État du système" \
      "10" "Monitoring live" \
      "11" "Logs MintSCRIPTS" \
      "12" "Mode ALERTE ROUGE" \
      "13" "Mode Furtif" \
      "0" "Quitter OS MODE" \
      3>&1 1>&2 2>&3
    ) || CHOICE="0"

    case "$CHOICE" in
      1) run_pack "techsys-pack.sh" ;;
      2) run_pack "dev-pack.sh" ;;
      3) run_pack "gaming-pack.sh" ;;
      4) run_pack "network-pack.sh" ;;
      5) run_pack "graphic-pack.sh" ;;
      6) run_pack "cinnamon-ultimate.sh" ;;
      7) run_pack "security-pack.sh" ;;
      8) run_pack "ultimate-pack.sh" ;;
      9) system_status ;;
      10) monitor_live ;;
      11) view_logs ;;
      12) mode_alerte_rouge ;;
      13) mode_furtif ;;
      0) clear; exit 0 ;;
    esac
  done
}

menu_fzf() {
  while true; do
    banner_os
    echo "Sélectionnez une action (fzf) :"
    echo
    local options=(
      "1 TechSys Pack"
      "2 Dev Pack"
      "3 Gaming Pack"
      "4 Network Pack"
      "5 Graphic Pack"
      "6 Cinnamon Ultimate"
      "7 Security Pack"
      "8 Ultimate Pack"
      "9 System Status"
      "10 Monitoring live"
      "11 Logs MintSCRIPTS"
      "12 Mode ALERTE ROUGE"
      "13 Mode Furtif"
      "0 Quitter"
    )
    local choice
    choice=$(printf '%s\n' "${options[@]}" | fzf --prompt="OS MODE > " --height=80% --border) || { clear; exit 0; }
    choice="${choice%% *}"

    case "$choice" in
      1) run_pack "techsys-pack.sh" ;;
      2) run_pack "dev-pack.sh" ;;
      3) run_pack "gaming-pack.sh" ;;
      4) run_pack "network-pack.sh" ;;
      5) run_pack "graphic-pack.sh" ;;
      6) run_pack "cinnamon-ultimate.sh" ;;
      7) run_pack "security-pack.sh" ;;
      8) run_pack "ultimate-pack.sh" ;;
      9) system_status ;;
      10) monitor_live ;;
      11) view_logs ;;
      12) mode_alerte_rouge ;;
      13) mode_furtif ;;
      0) clear; exit 0 ;;
    esac
  done
}

menu_basic() {
  while true; do
    banner_os
    cat <<EOF
[1] TechSys Pack
[2] Dev Pack
[3] Gaming Pack
[4] Network Pack
[5] Graphic Pack
[6] Cinnamon Ultimate
[7] Security Pack
[8] Ultimate Pack
[9] État du système
[10] Monitoring live
[11] Logs MintSCRIPTS
[12] Mode ALERTE ROUGE
[13] Mode Furtif
[0] Quitter
EOF
    echo
    read -rp "Choix : " CHOICE || CHOICE="0"
    case "$CHOICE" in
      1) run_pack "techsys-pack.sh" ;;
      2) run_pack "dev-pack.sh" ;;
      3) run_pack "gaming-pack.sh" ;;
      4) run_pack "network-pack.sh" ;;
      5) run_pack "graphic-pack.sh" ;;
      6) run_pack "cinnamon-ultimate.sh" ;;
      7) run_pack "security-pack.sh" ;;
      8) run_pack "ultimate-pack.sh" ;;
      9) system_status ;;
      10) monitor_live ;;
      11) view_logs ;;
      12) mode_alerte_rouge ;;
      13) mode_furtif ;;
      0) clear; exit 0 ;;
    esac
  done
}

# ===================== Point d’entrée =====================
case "$TUI_MODE" in
  whiptail|dialog) menu_whiptail ;;
  fzf) menu_fzf ;;
  *) menu_basic ;;
esac
