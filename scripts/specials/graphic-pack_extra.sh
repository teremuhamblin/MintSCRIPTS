#!/usr/bin/env bash
# =====================================================================
#  MintSCRIPTS — Cinnamon Ultimate Pack
#  Version : 1.0
#  Compatibilité : Linux Mint 22 Cinnamon
#  Style : EBrigade OS V2 (fictif, éthique)
# =====================================================================

set -euo pipefail
IFS=$'\n\t'

C_RESET="\e[0m"; C_GREEN="\e[32m"; C_YELLOW="\e[33m"; C_RED="\e[31m"

if [[ $EUID -ne 0 ]]; then
  printf "%s[ERREUR] Exécuter en root.%s\n" "$C_RED" "$C_RESET"
  exit 1
fi

LOG_DIR="/var/log/mintscripts"
LOG_FILE="$LOG_DIR/cinnamon-ultimate.log"
mkdir -p "$LOG_DIR"; touch "$LOG_FILE"

log(){ printf "%s[CINNAMON] %s%s\n" "$C_GREEN" "$1" "$C_RESET" | tee -a "$LOG_FILE"; }

# =====================================================================
# 1. Installation thèmes & icônes
# =====================================================================
log "Installation thèmes GTK & icônes..."
apt install -y arc-theme papirus-icon-theme materia-gtk-theme yaru-theme-gtk

# =====================================================================
# 2. Extensions Cinnamon
# =====================================================================
log "Installation extensions Cinnamon..."
apt install -y cinnamon-spices-extensions cinnamon-spices-applets cinnamon-spices-themes

# =====================================================================
# 3. Optimisation visuelle
# =====================================================================
log "Optimisation visuelle Cinnamon..."

# Animations
dconf write /org/cinnamon/muffin/enable-animations true

# Ombres
dconf write /org/cinnamon/muffin/shadow-radius 18
dconf write /org/cinnamon/muffin/shadow-opacity 0.75

# Fractional scaling
gsettings set org.cinnamon.muffin experimental-features "['x11-randr-fractional-scaling']"

# =====================================================================
# 4. Ergonomie & productivité
# =====================================================================
log "Configuration ergonomique..."

# Taille icônes panel
dconf write /org/cinnamon/panel-zone-icon-size 18

# Raccourcis
gsettings set org.cinnamon.desktop.keybindings.media-keys terminal "['<Primary><Alt>T']"

# =====================================================================
# 5. Thèmes par défaut
# =====================================================================
log "Application du thème Ultimate..."

gsettings set org.cinnamon.desktop.interface gtk-theme "Mint-Y-Dark"
gsettings set org.cinnamon.desktop.interface icon-theme "Papirus-Dark"
gsettings set org.cinnamon.desktop.interface cursor-theme "Breeze"
gsettings set org.cinnamon.desktop.interface font-name "Roboto 10"

# =====================================================================
# 6. Wallpapers tactiques
# =====================================================================
log "Installation wallpapers tactiques..."

WALL_DIR="/usr/share/backgrounds/mintscripts"
mkdir -p "$WALL_DIR"

curl -s -o "$WALL_DIR/ultimate-dark.jpg" https://picsum.photos/1920/1080?grayscale
curl -s -o "$WALL_DIR/ultimate-blue.jpg" https://picsum.photos/1920/1080
curl -s -o "$WALL_DIR/ultimate-red.jpg" https://picsum.photos/1920/1080?blur=3

gsettings set org.cinnamon.desktop.background picture-uri "file://$WALL_DIR/ultimate-dark.jpg"

# =====================================================================
# 7. Nettoyage
# =====================================================================
log "Nettoyage..."
apt autoremove -y

log "Cinnamon Ultimate Pack installé avec succès."
