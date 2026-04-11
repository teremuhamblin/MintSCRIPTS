#!/usr/bin/env bash
# =====================================================================
#  MintSCRIPTS — TechSys Pack (Pack Technique & Système)
#  Version : 1.0
#  Compatibilité : Linux Mint 22 Cinnamon (Ubuntu 24.04)
#  Style : EBrigade OS V2 (fictif, éthique)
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
LOG_FILE="$LOG_DIR/techsys-pack.log"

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
# 1. Upgrade Pack — Mise à jour & maintenance
# =====================================================================
log "Mise à jour complète du système..."
apt update -y && apt upgrade -y
apt autoremove -y
apt autoclean -y

# =====================================================================
# 2. Repository Pack — Dépôts & clés GPG
# =====================================================================
log "Ajout de dépôts techniques fiables..."

apt install -y software-properties-common gnupg2

# Dépôt Universe (souvent utile)
add-apt-repository -y universe

# Dépôt Multiverse
add-apt-repository -y multiverse

# Dépôt pour outils réseau avancés
add-apt-repository -y ppa:wireshark-dev/stable || warn "Impossible d'ajouter le PPA Wireshark."

apt update -y

# =====================================================================
# 3. Performance Pack — Optimisations système
# =====================================================================
log "Application des optimisations système..."

cat >/etc/sysctl.d/90-mintscripts-techsys.conf <<EOF
# Optimisations CPU & réseau
net.ipv4.tcp_fastopen = 3
net.core.default_qdisc = fq
net.ipv4.tcp_congestion_control = bbr

# Optimisations mémoire
vm.swappiness = 10
vm.dirty_ratio = 10
vm.dirty_background_ratio = 5

# Optimisations SSD
vm.vfs_cache_pressure = 50
EOF

sysctl --system

# =====================================================================
# 4. System Tools Pack — Outils techniques & diagnostics
# =====================================================================
log "Installation des outils techniques..."

apt install -y \
  htop \
  iotop \
  iftop \
  nmap \
  sysstat \
  lm-sensors \
  smartmontools \
  neofetch \
  btop \
  strace \
  lsof \
  net-tools

# Activer sysstat
systemctl enable --now sysstat

# =====================================================================
# 5. Network Tools Pack — Analyse & tests réseau
# =====================================================================
log "Installation des outils réseau..."

apt install -y \
  traceroute \
  iperf3 \
  dnsutils \
  tcpdump \
  wireshark

# =====================================================================
# 6. Boot Optimization Pack — Optimisation du démarrage
# =====================================================================
log "Optimisation du démarrage..."

systemctl disable --now cups.service || true
systemctl disable --now avahi-daemon.service || true
systemctl disable --now bluetooth.service || true

# =====================================================================
# 7. Rollback Engine — Restauration système
# =====================================================================
rollback() {
  warn "Rollback TechSys Pack en cours..."

  rm -f /etc/sysctl.d/90-mintscripts-techsys.conf
  sysctl --system

  warn "Rollback terminé."
}

# =====================================================================
# 8. Fin & gestion des arguments
# =====================================================================
log "TechSys Pack installé avec succès."
log "Options disponibles : --rollback"

case "${1-}" in
  --rollback) rollback ;;
  *) ;;
esac
