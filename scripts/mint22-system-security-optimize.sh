#!/usr/bin/env bash
# =====================================================================
#  MintSCRIPTS — Optimisation & Sécurité Système
#  Version : 1.0
#  Compatibilité : Linux Mint 22 Cinnamon (Ubuntu 24.04)
#  Style : Immersif et éthique)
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

if ! ping -c1 -W1 8.8.8.8 >/dev/null 2>&1; then
  printf "%s[ERREUR] Aucun accès réseau. Impossible de continuer.%s\n" "$C_RED" "$C_RESET"
  exit 1
fi

# ===================== Logging =====================
LOG_DIR="/var/log/mintscripts"
LOG_FILE="$LOG_DIR/system-optimize.log"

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

# ===================== Mise à jour =====================
log "Mise à jour du système..."
apt update -y && apt upgrade -y

# ===================== Firewall =====================
log "Configuration du firewall UFW..."
ufw default deny incoming
ufw default allow outgoing
ufw allow OpenSSH
ufw --force enable

# ===================== Fail2ban =====================
log "Installation & configuration Fail2ban..."
apt install -y fail2ban

cat >/etc/fail2ban/jail.local <<EOF
[sshd]
enabled = true
maxretry = 4
bantime = 1h
EOF

systemctl restart fail2ban

# ===================== Hardening SSH =====================
log "Durcissement SSH..."
sed -i 's/^#PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config
sed -i 's/^#PermitRootLogin yes/PermitRootLogin no/' /etc/ssh/sshd_config
systemctl restart sshd

# ===================== Optimisations sysctl =====================
log "Optimisation sysctl (réseau, mémoire, I/O)..."

cat >/etc/sysctl.d/99-mintscripts.conf <<EOF
# Réseau
net.ipv4.tcp_fastopen = 3
net.core.default_qdisc = fq
net.ipv4.tcp_congestion_control = bbr

# Mémoire
vm.swappiness = 10
vm.vfs_cache_pressure = 50

# I/O
fs.inotify.max_user_watches = 524288
EOF

sysctl --system

# ===================== Journald =====================
log "Optimisation journald..."
cat >/etc/systemd/journald.conf.d/mintscripts.conf <<EOF
[Journal]
SystemMaxUse=200M
Compress=yes
EOF

systemctl restart systemd-journald

# ===================== Services inutiles =====================
log "Désactivation des services inutiles..."
systemctl disable --now bluetooth.service || true

# ===================== Nettoyage =====================
log "Nettoyage du système..."
apt autoremove -y
apt autoclean -y

log "Optimisation système terminée."
