#!/usr/bin/env bash
# =====================================================================
#  MintSCRIPTS — Graphic Pack Ultimate Edition
#  Version : 2.0
#  Compatibilité : Linux Mint 22 Cinnamon
#  Style : Immersif et éthique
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
  printf "%s[ERREUR] Ce script doit être exécuté en root.%s\n" "$C_RED" "$C_RESET"
  exit 1
fi

# ===================== Logging =====================
LOG_DIR="/var/log/mintscripts"
LOG_FILE="$LOG_DIR/graphic-pack.log"

mkdir -p "$LOG_DIR"
touch "$LOG_FILE"

log() {
  printf "%s[INFO] %s%s\n" "$C_GREEN" "$1" "$C_RESET" | tee -a "$LOG_FILE"
}

warn() {
  printf "%s[WARN] %s%s\n" "$C_YELLOW" "$1" "$C_RESET" | tee -a "$LOG_FILE"
}

crit() {
  printf "%s[CRIT] %s%s\n" "$C_RED" "$1" "$C_RESET" | tee -a "$LOG_FILE"
}

# =====================================================================
# 1. Installation des thèmes GTK
# =====================================================================
log "Installation des thèmes GTK..."
apt install -y arc-theme materia-gtk-theme yaru-theme-gtk adwaita-icon-theme-full

# =====================================================================
# 2. Installation des icônes
# =====================================================================
log "Installation des packs d’icônes..."
apt install -y papirus-icon-theme numix-icon-theme numix-icon-theme-circle breeze-icon-theme

# =====================================================================
# 3. Installation des curseurs premium
# =====================================================================
log "Installation des curseurs premium..."
apt install -y breeze-cursor-theme capitaine-cursors xcursor-themes

# =====================================================================
# 4. Installation des polices
# =====================================================================
log "Installation des polices..."
apt install -y fonts-firacode fonts-roboto fonts-ubuntu fonts-noto fonts-noto-color-emoji

# =====================================================================
# 5. Effets visuels avancés (Ultimate Graphic Mode)
# =====================================================================
log "Activation des effets visuels avancés..."

# Animations
dconf write /org/cinnamon/muffin/enable-animations true

# Ombres
dconf write /org/cinnamon/muffin/shadow-radius 18
dconf write /org/cinnamon/muffin/shadow-opacity 0.75

# Transparence panel
dconf write /org/cinnamon/theme/name "'Mint-Y-Dark'"
dconf write /org/cinnamon/panel-zone-icon-size 18

# Fractional scaling
gsettings set org.cinnamon.muffin experimental-features "['x11-randr-fractional-scaling']"

# =====================================================================
# 6. Extensions Cinnamon
# =====================================================================
log "Installation des extensions Cinnamon..."
apt install -y cinnamon-spices-extensions cinnamon-spices-applets cinnamon-spices-themes

# =====================================================================
# 7. Wallpaper Engine Lite
# =====================================================================
log "Installation du Wallpaper Engine Lite..."

WALL_DIR="/usr/share/backgrounds/mintscripts"
mkdir -p "$WALL_DIR"

# Ajout de 3 wallpapers tactiques
curl -s -o "$WALL_DIR/ops-dark.jpg" https://picsum.photos/1920/1080?grayscale
curl -s -o "$WALL_DIR/ops-blue.jpg" https://picsum.photos/1920/1080
curl -s -o "$WALL_DIR/ops-red.jpg" https://picsum.photos/1920/1080?blur=3

gsettings set org.cinnamon.desktop.background picture-uri "file://$WALL_DIR/ops-dark.jpg"

# =====================================================================
# 8. Theme Switcher Engine (préparation TUI)
# =====================================================================
log "Activation du Theme Switcher Engine..."

THEME_DIR="/usr/share/mintscripts/themes"
mkdir -p "$THEME_DIR"

cat >"$THEME_DIR/theme-list.conf" <<EOF
Mint-Y-Dark
Materia-Dark
Arc-Dark
Yaru-Dark
EOF

# =====================================================================
# 9. Modes spéciaux
# =====================================================================

mode_alerte_rouge() {
  log "Activation du mode ALERTE ROUGE..."
  gsettings set org.cinnamon.desktop.interface gtk-theme "Yaru-red"
  gsettings set org.cinnamon.desktop.interface icon-theme "Papirus"
  gsettings set org.cinnamon.desktop.background picture-uri "file://$WALL_DIR/ops-red.jpg"
}

mode_furtif() {
  log "Activation du mode furtif graphique..."
  gsettings set org.cinnamon.desktop.interface gtk-theme "Mint-Y-Dark"
  gsettings set org.cinnamon.desktop.interface icon-theme "Papirus-Dark"
  gsettings set org.cinnamon.desktop.background picture-uri "file://$WALL_DIR/ops-dark.jpg"
}

# =====================================================================
# 10. Rollback Engine
# =====================================================================
rollback() {
  warn "Rollback graphique en cours..."
  gsettings reset-recursively org.cinnamon.desktop.interface
  gsettings reset-recursively org.cinnamon.desktop.background
  gsettings reset-recursively org.cinnamon.muffin
  warn "Rollback terminé."
}

# =====================================================================
# 11. Application du thème par défaut
# =====================================================================
log "Application du thème graphique MintSCRIPTS..."

gsettings set org.cinnamon.desktop.interface gtk-theme "Mint-Y-Dark"
gsettings set org.cinnamon.desktop.interface icon-theme "Papirus-Dark"
gsettings set org.cinnamon.desktop.interface cursor-theme "Breeze"
gsettings set org.cinnamon.desktop.interface font-name "Roboto 10"

log "Pack graphique Ultimate installé avec succès."
log "Modes disponibles : --alerte-rouge | --furtif | --rollback"

# =====================================================================
# 12. Gestion des arguments
# =====================================================================
case "${1-}" in
  --alerte-rouge) mode_alerte_rouge ;;
  --furtif) mode_furtif ;;
  --rollback) rollback ;;
  *) ;;
esac
