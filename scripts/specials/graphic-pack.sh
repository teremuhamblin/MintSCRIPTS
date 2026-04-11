#!/usr/bin/env bash
# =====================================================================
#  MintSCRIPTS — Graphic Pack (Thèmes, Icônes, Cursors, Effets Visuels)
#  Version : 1.0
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

# ===================== Début =====================
log "Initialisation du pack graphique complet MintSCRIPTS..."

# =====================================================================
# 1. Installation des thèmes GTK
# =====================================================================
log "Installation des thèmes GTK..."

apt install -y \
  arc-theme \
  materia-gtk-theme \
  adwaita-icon-theme-full \
  yaru-theme-gtk

# =====================================================================
# 2. Installation des icônes
# =====================================================================
log "Installation des packs d’icônes..."

apt install -y \
  papirus-icon-theme \
  numix-icon-theme \
  numix-icon-theme-circle \
  breeze-icon-theme

# =====================================================================
# 3. Installation des curseurs
# =====================================================================
log "Installation des curseurs..."

apt install -y \
  breeze-cursor-theme \
  capitaine-cursors \
  xcursor-themes

# =====================================================================
# 4. Installation des polices
# =====================================================================
log "Installation des polices..."

apt install -y \
  fonts-firacode \
  fonts-roboto \
  fonts-ubuntu \
  fonts-noto \
  fonts-noto-color-emoji

# =====================================================================
# 5. Effets visuels & transparence
# =====================================================================
log "Activation des effets visuels..."

# Transparence du panel
dconf write /org/cinnamon/theme/name "'Mint-Y-Dark'"
dconf write /org/cinnamon/panel-zone-icon-size 18

# Effets de fenêtres
dconf write /org/cinnamon/muffin/enable-animations true
dconf write /org/cinnamon/muffin/resize-threshold 24

# Ombres
dconf write /org/cinnamon/muffin/shadow-radius 12
dconf write /org/cinnamon/muffin/shadow-opacity 0.6

# =====================================================================
# 6. Extensions Cinnamon
# =====================================================================
log "Installation des extensions Cinnamon..."

apt install -y \
  cinnamon-spices-extensions \
  cinnamon-spices-applets \
  cinnamon-spices-themes

# Activation d’extensions utiles
dconf write /org/cinnamon/enabled-applets "['panel-launchers@cinnamon.org', 'window-list@cinnamon.org', 'calendar@cinnamon.org']"

# =====================================================================
# 7. Configuration esthétique globale
# =====================================================================
log "Application des paramètres esthétiques..."

# Thème GTK
gsettings set org.cinnamon.desktop.interface gtk-theme "Mint-Y-Dark"

# Thème icônes
gsettings set org.cinnamon.desktop.interface icon-theme "Papirus-Dark"

# Curseur
gsettings set org.cinnamon.desktop.interface cursor-theme "Breeze"

# Police
gsettings set org.cinnamon.desktop.interface font-name "Roboto 10"
gsettings set org.cinnamon.desktop.wm.preferences titlebar-font "Roboto Bold 10"

# =====================================================================
# 8. Optimisation graphique
# =====================================================================
log "Optimisation graphique..."

# Accélération matérielle
gsettings set org.cinnamon.muffin experimental-features "['x11-randr-fractional-scaling']"

# Fractional scaling
gsettings set org.cinnamon.desktop.interface scaling-factor 1

# =====================================================================
# 9. Nettoyage
# =====================================================================
log "Nettoyage..."
apt autoremove -y

log "Pack graphique complet installé avec succès."
