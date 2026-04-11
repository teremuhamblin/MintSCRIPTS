#!/usr/bin/env bash
# =====================================================================
#  MintSCRIPTS — Personnalisation & Multimédia Cinnamon
#  Version : 1.0
#  Compatibilité : Linux Mint 22 Cinnamon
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
LOG_FILE="$LOG_DIR/desktop-media.log"

mkdir -p "$LOG_DIR"
touch "$LOG_FILE"

log() {
  printf "%s[INFO] %s%s\n" "$C_GREEN" "$1" "$C_RESET" | tee -a "$LOG_FILE"
}

# ===================== Codecs & multimédia =====================
log "Installation des codecs multimédia..."
apt install -y ubuntu-restricted-extras ffmpeg vlc

# ===================== PipeWire =====================
log "Optimisation PipeWire..."
apt install -y pipewire pipewire-audio-client-libraries wireplumber

systemctl --user enable --now pipewire.service
systemctl --user enable --now wireplumber.service

# ===================== Thèmes & icônes =====================
log "Installation des thèmes & icônes..."
apt install -y arc-theme papirus-icon-theme

# ===================== Polices =====================
log "Installation des polices..."
apt install -y fonts-firacode fonts-roboto

# ===================== Personnalisation Cinnamon =====================
log "Personnalisation Cinnamon..."

# Désactivation animations lourdes
dconf write /org/cinnamon/muffin/enable-animations false
dconf write /org/cinnamon/desktop-effects/effects-enabled false

# Optimisation du panel
dconf write /org/cinnamon/panel-zone-icon-size 18

# ===================== Raccourcis clavier =====================
log "Configuration des raccourcis clavier..."

# Terminal
gsettings set org.cinnamon.desktop.keybindings.media-keys terminal "['<Primary><Alt>T']"

# ===================== Nettoyage =====================
log "Nettoyage..."
apt autoremove -y

log "Personnalisation & multimédia terminés."
