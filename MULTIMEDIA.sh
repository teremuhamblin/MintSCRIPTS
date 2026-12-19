#!/usr/bin/env bash
# MULTIMEDIA.sh - Codecs, audio et personnalisation Cinnamon (Linux Mint 22)
# Usage: sudo ./MULTIMEDIA.sh
set -Eeuo pipefail
IFS=$'\n\t'

readonly C_R=$'\e[31m' C_G=$'\e[32m' C_Y=$'\e[33m' C_B=$'\e[34m' C_0=$'\e[0m'
LOG_DIR="${LOG_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/logs}"
mkdir -p "$LOG_DIR" 2>/dev/null || LOG_DIR="/tmp"
LOG_FILE="$LOG_DIR/$(basename "$0" .sh)-$(date +%F_%H%M%S).log"
WARNINGS=0

_log(){ printf '%s[%s]%s %s\n' "$1" "$2" "$C_0" "$3"; printf '%s [%s] %s\n' "$(date +%T)" "$2" "$3" >>"$LOG_FILE"; }
info(){ _log "$C_B" INFO "$*"; }
ok(){   _log "$C_G" OK   "$*"; }
warn(){ _log "$C_Y" WARN "$*"; WARNINGS=$((WARNINGS+1)); }
err(){  _log "$C_R" ERR  "$*" >&2; }
die(){  err "$*"; exit 1; }
trap 'err "Erreur ligne $LINENO (code $?) - voir $LOG_FILE"' ERR

require_bash(){ (( BASH_VERSINFO[0] >= 5 )) || die "Bash 5+ requis."; }
require_root(){ [[ $EUID -eq 0 ]] || die "Lancez ce script avec sudo."; }
require_mint(){ . /etc/os-release; [[ "${ID:-}" == linuxmint || "${ID_LIKE:-}" == *ubuntu* ]] || die "Système non supporté."; }
require_net(){ ping -c1 -W3 1.1.1.1 &>/dev/null || die "Pas de connexion réseau."; }
confirm(){ local a; read -r -p "$1 [o/N] " a || true; [[ "${a:-}" =~ ^[oOyY]$ ]]; }

apt_run(){
  if ! DEBIAN_FRONTEND=noninteractive apt-get "$@" >>"$LOG_FILE" 2>&1; then
    err "apt-get $* a échoué. Dernières lignes du log :"; tail -n 15 "$LOG_FILE" >&2; return 1
  fi
}
need_pkgs(){
  local missing=() p
  for p in "$@"; do dpkg -s "$p" &>/dev/null || missing+=("$p"); done
  if ((${#missing[@]})); then info "Installation : ${missing[*]}"; apt_run install -y "${missing[@]}"; fi
}

# --- Exécution dans la session de l'utilisateur réel ---
run_as_user(){
  sudo -u "$REAL_USER" env \
    XDG_RUNTIME_DIR="/run/user/$REAL_UID" \
    DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$REAL_UID/bus" "$@"
}
gui_available(){ [[ -S "/run/user/$REAL_UID/bus" ]]; }
gkey_exists(){ run_as_user gsettings list-keys "$1" 2>/dev/null | grep -qx "$2"; }
gset(){
  local schema="$1" key="$2" value="$3"
  if ! gkey_exists "$schema" "$key"; then warn "Clé absente (ignorée) : $schema $key"; return 0; fi
  if run_as_user gsettings set "$schema" "$key" "$value" 2>>"$LOG_FILE"; then
    info "gsettings $schema $key = $value"
  else warn "Échec gsettings : $schema $key"; fi
}
theme_exists(){ [[ -d "/usr/share/themes/$1" || -d "$USER_HOME/.themes/$1" || -d "$USER_HOME/.local/share/themes/$1" ]]; }

# --- 1. Codecs ---
install_codecs(){
  info "Codecs et outils multimédia"
  apt_run update
  need_pkgs mint-meta-codecs ffmpeg vlc mpv gstreamer1.0-libav gstreamer1.0-plugins-good \
    gstreamer1.0-plugins-bad gstreamer1.0-plugins-ugly yt-dlp mediainfo pulseaudio-utils
  ok "Codecs installés"
}

# --- 2. Audio ---
audio_server(){
  if gui_available && run_as_user pactl info 2>/dev/null | grep -qi 'on PipeWire'; then echo pipewire
  elif gui_available && run_as_user pactl info &>/dev/null; then echo pulseaudio
  else echo unknown; fi
}
tune_pipewire(){
  local d="$USER_HOME/.config/pipewire/pipewire.conf.d"
  sudo -u "$REAL_USER" mkdir -p "$d"
  sudo -u "$REAL_USER" tee "$d/99-mintscripts.conf" >/dev/null <<'EOF'
context.properties = {
    default.clock.rate          = 48000
    default.clock.allowed-rates = [ 44100 48000 96000 ]
    default.clock.quantum       = 1024
    default.clock.min-quantum   = 32
}
EOF
  run_as_user systemctl --user restart pipewire pipewire-pulse wireplumber 2>>"$LOG_FILE" \
    || warn "Redémarrage PipeWire impossible : déconnectez-vous puis reconnectez-vous"
  ok "PipeWire optimisé"
}
tune_pulseaudio(){
  local f="$USER_HOME/.config/pulse"
  sudo -u "$REAL_USER" mkdir -p "$f"
  sudo -u "$REAL_USER" tee "$f/daemon.conf" >/dev/null <<'EOF'
resample-method = speex-float-5
flat-volumes = no
avoid-resampling = yes
EOF
  run_as_user pulseaudio -k 2>>"$LOG_FILE" || true
  ok "PulseAudio optimisé"
}
tune_audio(){
  info "Audio"
  case "$(audio_server)" in
    pipewire)   tune_pipewire ;;
    pulseaudio)
      tune_pulseaudio
      if confirm "Migrer vers PipeWire (remplace le serveur PulseAudio) ?"; then
        need_pkgs pipewire pipewire-pulse wireplumber pipewire-audio-client-libraries
        run_as_user systemctl --user --now enable pipewire pipewire-pulse wireplumber 2>>"$LOG_FILE" || true
        tune_pipewire; warn "Reconnectez votre session pour finaliser PipeWire"
      fi ;;
    *) warn "Serveur audio non détecté (pas de session graphique) : étape ignorée" ;;
  esac
}

# --- 3. Cinnamon ---
customize_cinnamon(){
  gui_available || { warn "Session graphique introuvable : personnalisation ignorée"; return 0; }
  info "Personnalisation Cinnamon"
  need_pkgs papirus-icon-theme fonts-firacode fonts-inter fonts-noto-color-emoji
  local theme="Mint-Y-Dark-Aqua"
  if theme_exists "$theme"; then
    gset org.cinnamon.desktop.interface gtk-theme "'$theme'"
    gset org.cinnamon.theme name "'$theme'"
  else warn "Thème $theme introuvable : thème conservé"; fi
  gset org.cinnamon.desktop.interface icon-theme "'Papirus-Dark'"
  gset org.cinnamon.desktop.interface font-name "'Inter 10'"
  gset org.cinnamon.desktop.interface monospace-font-name "'Fira Code 11'"
  gset org.gnome.desktop.interface monospace-font-name "'Fira Code 11'"
  gset org.cinnamon.desktop.interface clock-use-24h true
  gset org.cinnamon desktop-effects true
  gset org.cinnamon.desktop.interface enable-animations true
  ok "Thème, icônes et polices traités"
}
shortcuts(){
  gui_available || return 0
  info "Raccourcis clavier"
  local s=org.cinnamon.desktop.keybindings.media-keys
  gset "$s" terminal   "['<Super>t']"
  gset "$s" home       "['<Super>e']"
  gset "$s" screensaver "['<Super>l']"
  ok "Super+T terminal, Super+E fichiers, Super+L verrouillage"
}

# --- 4. Fluidité (optionnelle) ---
fluidity(){
  info "Fluidité du bureau"
  local rot; rot="$(lsblk -dno ROTA "$(findmnt -no SOURCE / | sed 's/\[.*//')" 2>/dev/null | head -n1 || echo 0)"
  if [[ "${rot:-0}" == "1" ]] && confirm "Disque mécanique détecté : installer preload ?"; then
    need_pkgs preload; systemctl enable --now preload
  else info "preload ignoré (utile seulement sur disque mécanique)"; fi
  if swapon --show=NAME --noheadings | grep -q zram; then info "zram déjà actif"
  elif confirm "Installer zram-tools (swap compressé en RAM) ?"; then
    need_pkgs zram-tools; systemctl enable --now zramswap
  fi
  ok "Fluidité traitée"
}

main(){
  require_bash; require_root; require_mint; require_net
  REAL_USER="${SUDO_USER:-}"
  [[ -n $REAL_USER && $REAL_USER != root ]] || die "Utilisez sudo depuis une session utilisateur."
  REAL_UID="$(id -u "$REAL_USER")"
  USER_HOME="$(getent passwd "$REAL_USER" | cut -d: -f6)"
  info "Log : $LOG_FILE"
  gui_available || warn "Session graphique introuvable : audio et Cinnamon seront limités"
  install_codecs; tune_audio; customize_cinnamon; shortcuts; fluidity
  if (( WARNINGS )); then warn "Terminé avec $WARNINGS avertissement(s) - consultez le log."
  else ok "Terminé sans avertissement."; fi
  info "Reconnectez votre session pour tout appliquer."
}
main "$@"
