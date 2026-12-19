#!/usr/bin/env bash
# MULTIMEDIA.sh - Codecs, audio et personnalisation Cinnamon (Linux Mint 22)
# Usage : sudo ./MULTIMEDIA.sh [--yes] [--stealth] [--tactical] [--no-anim]
usage(){ cat <<EOF
Usage : sudo ./MULTIMEDIA.sh [options]
  -y, --yes     répond oui aux confirmations (sauf migration PipeWire)
  --stealth     sans animation, sans couleur, sans bip
  --tactical    mode ultra-tactique (bips)
  --no-anim     désactive les animations
  -h, --help    aide
EOF
}
set -Eeuo pipefail
IFS=$'\n\t'

SCRIPT_PATH="$(readlink -f "${BASH_SOURCE[0]}")"
SCRIPT_DIR="$(dirname "$SCRIPT_PATH")"
SCRIPT_NAME="$(basename "$SCRIPT_PATH" .sh)"
LOG_DIR="${LOG_DIR:-$SCRIPT_DIR/../logs}"
mkdir -p "$LOG_DIR" 2>/dev/null || LOG_DIR="/tmp"
LOG_FILE="$LOG_DIR/$SCRIPT_NAME-$(date +%F_%H%M%S).log"
ASSUME_YES=0; OPT_STEALTH=0; OPT_TACTICAL=0; OPT_NOANIM=0
WARNINGS=0; STEP_N=0; ANIM_ON=0; HAVE_ANIM=0

# --- Module d'animation (optionnel, même dossier) ---
if [[ -r "$SCRIPT_DIR/ANIMATION.sh" ]]; then
  # shellcheck source=ANIMATION.sh
  source "$SCRIPT_DIR/ANIMATION.sh"; HAVE_ANIM=1
else
  anim_init(){ :; }; anim_banner(){ :; }; anim_radar(){ :; }; anim_alert(){ :; }
  anim_fade_in(){ printf '%s\n' "$1"; }; anim_fade_out(){ :; }; anim_cleanup(){ :; }
fi
fx(){ if (( ANIM_ON )); then "$@"; fi; return 0; }

setup_ui(){
  local o=()
  (( OPT_STEALTH ))  && o+=(stealth)
  (( OPT_TACTICAL )) && o+=(tactical)
  anim_init "${o[@]}"
  if (( HAVE_ANIM && ! OPT_NOANIM && ! OPT_STEALTH )) && [[ -t 1 ]]; then ANIM_ON=1; fi
  if [[ -t 1 && -z "${NO_COLOR:-}" ]] && (( ! OPT_STEALTH )); then
    C_R=$'\e[31m'; C_G=$'\e[32m'; C_Y=$'\e[33m'; C_B=$'\e[34m'; C_0=$'\e[0m'
  else C_R=""; C_G=""; C_Y=""; C_B=""; C_0=""; fi
}

_log(){ printf '%s[%s]%s %s\n' "$1" "$2" "$C_0" "$3"; printf '%s [%s] %s\n' "$(date +%T)" "$2" "$3" >>"$LOG_FILE"; }
info(){ _log "$C_B" INFO "$*"; }
ok(){   _log "$C_G" OK   "$*"; }
warn(){ _log "$C_Y" WARN "$*"; WARNINGS=$((WARNINGS+1)); }
err(){  _log "$C_R" ERR  "$*" >&2; }
die(){  err "$*"; exit 1; }
step(){
  STEP_N=$((STEP_N+1))
  if (( ANIM_ON )); then anim_fade_in "▶ Étape $STEP_N : $1"; printf '%s [STEP] %s\n' "$(date +%T)" "$1" >>"$LOG_FILE"
  else info "Étape $STEP_N : $1"; fi
}
on_err(){ err "Erreur ligne $1 (code $2) - voir $LOG_FILE"; fx anim_alert "Échec de l'étape $STEP_N"; }
trap 'on_err $LINENO $?' ERR
trap 'anim_cleanup' EXIT
trap 'die "Interrompu."' INT TERM

parse_common_args(){
  while (( $# )); do
    case "$1" in
      -y|--yes)    ASSUME_YES=1 ;;
      --stealth)   OPT_STEALTH=1 ;;
      --tactical)  OPT_TACTICAL=1 ;;
      --no-anim)   OPT_NOANIM=1 ;;
      -h|--help)   usage; exit 0 ;;
      *) echo "Option inconnue : $1 (voir --help)" >&2; exit 1 ;;
    esac
    shift
  done
}

require_bash(){ (( BASH_VERSINFO[0] >= 5 )) || die "Bash 5+ requis."; }
require_root(){ [[ $EUID -eq 0 ]] || die "Lancez ce script avec sudo."; }
require_mint(){ . /etc/os-release; [[ "${ID:-}" == linuxmint || "${ID_LIKE:-}" == *ubuntu* ]] || die "Système non supporté."; }
require_net(){ ping -c1 -W3 1.1.1.1 &>/dev/null || die "Pas de connexion réseau."; }

_ask(){ local a; read -r -p "$1 [o/N] " a || true; [[ "${a:-}" =~ ^[oOyY]$ ]]; }
confirm(){ (( ASSUME_YES )) && return 0; [[ -t 0 ]] || return 1; _ask "$1"; }
confirm_risky(){ [[ -t 0 ]] || return 1; _ask "$1"; }   # ignore --yes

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
finish(){
  if (( WARNINGS )); then warn "Terminé avec $((WARNINGS-1)) avertissement(s) - voir $LOG_FILE"
  else ok "Terminé sans avertissement."; fi
  fx anim_fade_out "Fin de séquence"
}

run_as_user(){
  sudo -u "$REAL_USER" env XDG_RUNTIME_DIR="/run/user/$REAL_UID" \
    DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$REAL_UID/bus" "$@"
}
gui_available(){ [[ -S "/run/user/$REAL_UID/bus" ]]; }
gkey_exists(){ run_as_user gsettings list-keys "$1" 2>/dev/null | grep -qx "$2"; }
gset(){
  local schema="$1" key="$2" value="$3"
  if ! gkey_exists "$schema" "$key"; then info "Clé absente (ignorée) : $schema $key"; return 0; fi
  if run_as_user gsettings set "$schema" "$key" "$value" 2>>"$LOG_FILE"; then info "gsettings $schema $key = $value"
  else warn "Échec gsettings : $schema $key"; fi
}
theme_exists(){ [[ -d "/usr/share/themes/$1" || -d "$USER_HOME/.themes/$1" || -d "$USER_HOME/.local/share/themes/$1" ]]; }

install_codecs(){
  step "Codecs et outils multimédia"
  apt_run update
  need_pkgs mint-meta-codecs ffmpeg vlc mpv gstreamer1.0-libav gstreamer1.0-plugins-good \
    gstreamer1.0-plugins-bad gstreamer1.0-plugins-ugly yt-dlp mediainfo pulseaudio-utils
  ok "Codecs installés"
}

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
    || warn "Redémarrage PipeWire impossible : reconnectez votre session"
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
  step "Audio"
  case "$(audio_server)" in
    pipewire) tune_pipewire ;;
    pulseaudio)
      tune_pulseaudio
      if confirm_risky "Migrer vers PipeWire (remplace le serveur PulseAudio) ?"; then
        need_pkgs pipewire pipewire-pulse wireplumber pipewire-audio-client-libraries
        run_as_user systemctl --user --now enable pipewire pipewire-pulse wireplumber 2>>"$LOG_FILE" || true
        tune_pipewire; warn "Reconnectez votre session pour finaliser PipeWire"
      fi ;;
    *) warn "Serveur audio non détecté (pas de session graphique) : étape ignorée" ;;
  esac
}

customize_cinnamon(){
  step "Personnalisation Cinnamon"
  gui_available || { warn "Session graphique introuvable : étape ignorée"; return 0; }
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
  step "Raccourcis clavier"
  gui_available || { warn "Session graphique introuvable : étape ignorée"; return 0; }
  local s=org.cinnamon.desktop.keybindings.media-keys
  gset "$s" terminal    "['<Super>t']"
  gset "$s" home        "['<Super>e']"
  gset "$s" screensaver "['<Super>l']"
  ok "Super+T terminal, Super+E fichiers, Super+L verrouillage"
}
fluidity(){
  step "Fluidité du bureau"
  local src rot
  src="$(findmnt -no SOURCE / | sed 's/\[.*//')"
  rot="$(lsblk -dno ROTA "$src" 2>/dev/null | head -n1 || true)"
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
  parse_common_args "$@"; setup_ui
  require_bash; require_root; require_mint; require_net
  REAL_USER="${SUDO_USER:-}"
  [[ -n $REAL_USER && $REAL_USER != root ]] || die "Utilisez sudo depuis une session utilisateur."
  REAL_UID="$(id -u "$REAL_USER")"
  USER_HOME="$(getent passwd "$REAL_USER" | cut -d: -f6)"
  fx anim_banner; fx anim_radar 5
  info "Log : $LOG_FILE"
  gui_available || warn "Session graphique introuvable : audio et Cinnamon seront limités"
  install_codecs; tune_audio; customize_cinnamon; shortcuts; fluidity
  info "Reconnectez votre session pour tout appliquer."
  finish
}
main "$@"
