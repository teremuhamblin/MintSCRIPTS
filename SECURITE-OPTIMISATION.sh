#!/usr/bin/env bash
# SECURITE-OPTIMISATION.sh - Durcissement et optimisation Linux Mint 22 Cinnamon
# Usage : sudo ./SECURITE-OPTIMISATION.sh [--yes] [--stealth] [--tactical] [--no-anim]
usage(){ cat <<EOF
Usage : sudo ./SECURITE-OPTIMISATION.sh [options]
  -y, --yes     répond oui aux confirmations (sauf désactivation de services)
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

BACKUP="/var/backups/mintscripts-$(date +%F_%H%M%S)"
backup(){ mkdir -p "$BACKUP"; [[ -e $1 ]] && cp -a "$1" "$BACKUP/" || true; }
has_unit(){ systemctl list-unit-files "$1.service" 2>/dev/null | grep -q "^$1.service"; }

setup_ufw(){
  step "Pare-feu UFW"; need_pkgs ufw
  ufw default deny incoming; ufw default allow outgoing
  if has_unit ssh && systemctl is-active --quiet ssh; then ufw limit 22/tcp; fi
  ufw logging low; ufw --force enable; ok "UFW actif"
}
setup_fail2ban(){
  step "Fail2ban"; need_pkgs fail2ban
  cat >/etc/fail2ban/jail.d/mintscripts.local <<EOF
[DEFAULT]
bantime  = 1h
findtime = 10m
maxretry = 5
backend  = systemd
[sshd]
enabled = true
EOF
  systemctl enable --now fail2ban; systemctl restart fail2ban; ok "Fail2ban configuré"
}
harden_ssh(){
  step "Hardening SSH"
  if ! has_unit ssh; then warn "Serveur OpenSSH absent : étape ignorée"; return 0; fi
  local home pw="yes"; home="$(getent passwd "${SUDO_USER:-root}" | cut -d: -f6)"
  if [[ -s "$home/.ssh/authorized_keys" && -z "${SSH_CONNECTION:-}" ]]; then pw="no"
  else warn "Clé SSH absente ou session SSH en cours : PasswordAuthentication conservé"; fi
  mkdir -p /etc/ssh/sshd_config.d; backup /etc/ssh/sshd_config
  cat >/etc/ssh/sshd_config.d/99-mintscripts.conf <<EOF
PermitRootLogin no
PasswordAuthentication $pw
PubkeyAuthentication yes
PermitEmptyPasswords no
X11Forwarding no
MaxAuthTries 3
LoginGraceTime 30
ClientAliveInterval 300
ClientAliveCountMax 2
EOF
  if sshd -t 2>>"$LOG_FILE"; then systemctl reload ssh; ok "SSH durci"
  else rm -f /etc/ssh/sshd_config.d/99-mintscripts.conf; warn "Config SSH invalide : annulée"; fi
}
tune_journald(){
  step "journald"; mkdir -p /etc/systemd/journald.conf.d
  printf '[Journal]\nSystemMaxUse=200M\nMaxRetentionSec=1month\nCompress=yes\nStorage=persistent\n' \
    >/etc/systemd/journald.conf.d/99-mintscripts.conf
  systemctl restart systemd-journald; ok "journald limité à 200M"
}
disable_services(){
  step "Services inutiles (confirmation individuelle)"
  local s
  for s in cups-browsed avahi-daemon bluetooth ModemManager; do
    has_unit "$s" || continue
    systemctl is-enabled --quiet "$s" 2>/dev/null || continue
    if confirm_risky "Désactiver $s ?"; then systemctl disable --now "$s"; ok "$s désactivé"
    else info "$s conservé"; fi
  done
}
tune_sysctl(){
  step "Optimisations sysctl"; backup /etc/sysctl.conf
  local cc="cubic"
  if modprobe tcp_bbr 2>>"$LOG_FILE"; then cc="bbr"; echo tcp_bbr >/etc/modules-load.d/mintscripts-bbr.conf
  else warn "BBR indisponible : cubic conservé"; fi
  cat >/etc/sysctl.d/99-mintscripts.conf <<EOF
net.ipv4.tcp_syncookies=1
net.ipv4.conf.all.rp_filter=1
net.ipv4.conf.default.rp_filter=1
net.ipv4.conf.all.accept_redirects=0
net.ipv6.conf.all.accept_redirects=0
net.ipv4.conf.all.send_redirects=0
net.ipv4.conf.all.accept_source_route=0
net.ipv4.conf.all.log_martians=1
net.ipv4.icmp_echo_ignore_broadcasts=1
net.ipv4.tcp_congestion_control=$cc
net.core.default_qdisc=fq
kernel.kptr_restrict=2
kernel.dmesg_restrict=1
fs.protected_hardlinks=1
fs.protected_symlinks=1
fs.protected_regular=2
vm.swappiness=10
vm.vfs_cache_pressure=50
vm.dirty_ratio=15
vm.dirty_background_ratio=5
EOF
  sysctl --system >>"$LOG_FILE" 2>&1 || warn "Certains paramètres sysctl ont été refusés"
  ok "sysctl appliqué"
}
maintenance(){
  step "Nettoyage et maintenance"
  apt_run update; need_pkgs unattended-upgrades
  apt_run autoremove -y; apt_run autoclean -y
  journalctl --vacuum-time=30d >>"$LOG_FILE" 2>&1 || true
  systemctl enable --now fstrim.timer 2>>"$LOG_FILE" || true
  ok "Maintenance terminée"
}

main(){
  parse_common_args "$@"; setup_ui
  require_bash; require_root; require_mint; require_net
  fx anim_banner; fx anim_radar 5
  info "Log : $LOG_FILE"
  confirm "Appliquer l'optimisation et le durcissement ?" || die "Annulé."
  need_pkgs curl ca-certificates
  setup_ufw; setup_fail2ban; harden_ssh; tune_journald; disable_services; tune_sysctl; maintenance
  info "Sauvegardes : $BACKUP - redémarrage conseillé."
  finish
}
main "$@"
