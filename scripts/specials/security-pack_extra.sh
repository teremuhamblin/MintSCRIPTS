#!/usr/bin/env bash
# =====================================================================
#  MintSCRIPTS — Security Pack (Durcissement Extrême)
#  Version : 1.0
#  Compatibilité : Linux Mint 22 Cinnamon
#  Style : Sécurité renforcée 
# =====================================================================

set -euo pipefail
IFS=$'\n\t'

C_RESET="\e[0m"; C_GREEN="\e[32m"; C_YELLOW="\e[33m"; C_RED="\e[31m"

if [[ $EUID -ne 0 ]]; then
  printf "%s[ERREUR] Exécuter en root.%s\n" "$C_RED" "$C_RESET"
  exit 1
fi

LOG_DIR="/var/log/mintscripts"
LOG_FILE="$LOG_DIR/security-pack.log"
mkdir -p "$LOG_DIR"; touch "$LOG_FILE"

log(){ printf "%s[SECURITY] %s%s\n" "$C_GREEN" "$1" "$C_RESET" | tee -a "$LOG_FILE"; }
warn(){ printf "%s[WARN] %s%s\n" "$C_YELLOW" "$1" "$C_RESET" | tee -a "$LOG_FILE"; }
crit(){ printf "%s[CRIT] %s%s\n" "$C_RED" "$1" "$C_RESET" | tee -a "$LOG_FILE"; }

# =====================================================================
# 1. Mise à jour & correctifs
# =====================================================================
log "Mise à jour du système..."
apt update -y && apt upgrade -y

# =====================================================================
# 2. Firewall UFW renforcé
# =====================================================================
log "Configuration UFW renforcée..."
ufw default deny incoming
ufw default allow outgoing
ufw allow OpenSSH
ufw allow 53
ufw allow 443
ufw --force enable

# =====================================================================
# 3. Fail2ban avancé
# =====================================================================
log "Installation Fail2ban..."
apt install -y fail2ban

cat >/etc/fail2ban/jail.local <<EOF
[sshd]
enabled = true
maxretry = 3
bantime = 2h
findtime = 10m
EOF

systemctl restart fail2ban

# =====================================================================
# 4. Hardening SSH
# =====================================================================
log "Durcissement SSH..."
sed -i 's/^#PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config
sed -i 's/^#PermitRootLogin yes/PermitRootLogin no/' /etc/ssh/sshd_config
sed -i 's/^#X11Forwarding yes/X11Forwarding no/' /etc/ssh/sshd_config
systemctl restart sshd

# =====================================================================
# 5. Kernel Hardening (sysctl)
# =====================================================================
log "Application des règles kernel hardening..."

cat >/etc/sysctl.d/99-mintscripts-security.conf <<EOF
kernel.kptr_restrict = 2
kernel.yama.ptrace_scope = 2
kernel.dmesg_restrict = 1
net.ipv4.conf.all.rp_filter = 1
net.ipv4.conf.default.rp_filter = 1
net.ipv4.conf.all.accept_redirects = 0
net.ipv4.conf.all.send_redirects = 0
EOF

sysctl --system

# =====================================================================
# 6. Auditd
# =====================================================================
log "Installation auditd..."
apt install -y auditd audispd-plugins
systemctl enable --now auditd

# =====================================================================
# 7. ClamAV (scan antivirus)
# =====================================================================
log "Installation ClamAV..."
apt install -y clamav clamav-daemon
systemctl enable --now clamav-daemon

# =====================================================================
# 8. Permissions critiques
# =====================================================================
log "Vérification des permissions critiques..."
chmod 700 /root
chmod 600 /etc/shadow

# =====================================================================
# 9. Nettoyage
# =====================================================================
log "Nettoyage..."
apt autoremove -y

log "Security Pack installé avec succès."
