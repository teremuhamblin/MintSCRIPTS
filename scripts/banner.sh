#!/usr/bin/env bash
# =====================================================================
#  MintSCRIPTS — Module Banner Technique
#  Style : Immersif et éthique
#  Objet : Animation d’accueil pour scripts MintSCRIPTS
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

# ===================== Vérification TTY =====================
if [[ ! -t 1 ]]; then
  # Pas de couleurs si sortie non interactive
  C_RESET=""; C_GREEN=""; C_CYAN=""; C_YELLOW=""; C_RED=""; C_DIM="";
fi

# ===================== Fonctions =====================

banner_clear() {
  printf "\033c"
}

banner_center() {
  local text="$1"
  local cols
  cols=$(tput cols 2>/dev/null || echo 80)
  printf "%*s\n" $(( (${#text} + cols) / 2 )) "$text"
}

banner_fade_in() {
  local text="$1"
  for i in {1..3}; do
    printf "%s%s%s\n" "$C_DIM" "$text" "$C_RESET"
    sleep 0.08
  done
  printf "%s%s%s\n" "$C_GREEN" "$text" "$C_RESET"
}

banner_radar() {
  local frames=(
    "[●···] SCAN"
    "[·●··] SCAN"
    "[··●·] SCAN"
    "[···●] SCAN"
    "[··●·] SCAN"
    "[·●··] SCAN"
  )

  for f in "${frames[@]}"; do
    banner_center "${C_CYAN}${f}${C_RESET}"
    sleep 0.08
  done
}

banner_scanline() {
  local cols
  cols=$(tput cols 2>/dev/null || echo 80)
  printf "%s" "$C_GREEN"
  for _ in $(seq 1 "$cols"); do
    printf "-"
    sleep 0.002
  done
  printf "%s\n" "$C_RESET"
}

banner_title() {
  banner_center "${C_GREEN}MintSCRIPTS — Optimisation Linux Mint 22${C_RESET}"
  banner_center "${C_CYAN}Suite technique de scripts avancés${C_RESET}"
}

banner_furtif() {
  printf "%s[FURTIF] Mode silencieux activé%s\n" "$C_YELLOW" "$C_RESET"
  sleep 0.2
}

# ===================== Animation principale =====================

banner_animation() {
  banner_clear
  banner_scanline
  banner_radar
  banner_fade_in ">> Initialisation MintSCRIPTS"
  sleep 0.15
  banner_fade_in ">> Chargement des modules"
  sleep 0.15
  banner_fade_in ">> Optimisation prête"
  sleep 0.15
  banner_scanline
  banner_title
  banner_scanline
}

# ===================== Mode furtif =====================

banner_silent() {
  printf "%sMintSCRIPTS — Mode furtif%s\n" "$C_DIM" "$C_RESET"
}

# ===================== Point d’entrée =====================

case "${1-}" in
  --silent|--furtif)
    banner_silent
    ;;
  *)
    banner_animation
    ;;
esac
