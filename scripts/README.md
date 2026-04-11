🟩 README.md — markdown
# MintSCRIPTS
- Suite tactique de scripts avancés pour optimiser Linux Mint 22 Cinnamon Edition

---

### 🛰️ Présentation
> MintSCRIPTS est une suite de scripts Bash hautement optimisés, conçus pour améliorer :
- la sécurité du système  
- la performance globale  
- la fluidité de Cinnamon  
- l’expérience multimédia  
- la personnalisation avancée  
- l’immersion terminal (style EBrigade OS V2)  

> Chaque script respecte les standards Bash 2025–2026 :  
set -euo pipefail, architecture modulaire, logs tactiques, sécurité renforcée, zéro fork inutile.

---

### 🟩 Scripts inclus
🟦 1. banner.sh — Module d’animation tactique

#### 🎯 Rôle
Affiche une animation immersive lors du lancement des scripts MintSCRIPTS.

#### 🧩 Fonctionnalités
- Animation radar dynamique  
- Effet fade‑in tactique  
- Scanline horizontale  
- Centrage automatique  
- Mode furtif (--silent)  
- Sans dépendances externes  
- Compatible avec tous les scripts MintSCRIPTS

#### 📌 Exemple d’utilisation
`bash
source "$(dirname "$0")/banner.sh"
banner_animation
`

---

🟦 2. mint22-system-security-optimize.sh — Sécurité & Optimisation Système

#### 🎯 Rôle
Durcir, sécuriser et optimiser Linux Mint 22 Cinnamon.

#### 🧩 Fonctionnalités
- Mise à jour complète du système  
- Firewall UFW renforcé  
- Fail2ban configuré  
- Hardening SSH (root interdit, password auth désactivée)  
- Optimisations sysctl (réseau, mémoire, I/O)  
- Optimisation journald  
- Désactivation des services inutiles  
- Nettoyage automatique  
- Logs tactiques dans /var/log/mintscripts/

#### 📌 Exécution
`bash
sudo ./mint22-system-security-optimize.sh
`

---

🟦 3. mint22-desktop-media-custom.sh — Personnalisation & Multimédia Cinnamon

#### 🎯 Rôle
Améliorer l’expérience utilisateur, la fluidité et le multimédia sur Cinnamon.

#### 🧩 Fonctionnalités
- Installation codecs & outils multimédia  
- Optimisation PipeWire / WirePlumber  
- Thèmes & icônes (Arc, Papirus)  
- Polices modernes (FiraCode, Roboto)  
- Désactivation des animations lourdes  
- Optimisation dconf pour Cinnamon  
- Raccourcis clavier personnalisés  
- Nettoyage final  
- Logs tactiques dans /var/log/mintscripts/

#### 📌 Exécution
`bash
sudo ./mint22-desktop-media-custom.sh
`

---

### 🟩 Arborescence recommandée

`
MintSCRIPTS/ scripts`

---

### 🟥 Section spéciale — Futurs scripts MintSCRIPTS (en développement)

Annonce officielle des modules tactiques à venir

MintSCRIPTS évolue vers une suite complète d’optimisation modulaire.  
Voici les prochains scripts prévus dans la roadmap :

---

🟧 1. mint22-network-boost.sh
Optimisation réseau avancée :  
- DNS over TLS  
- BBRv3  
- Optimisation MTU  
- Nettoyage NetworkManager  
- Mode “Low‑Latency OPS”

---

🟧 2. mint22-cinnamon-ultimate.sh
Personnalisation Cinnamon extrême :  
- thèmes dynamiques  
- presets dconf  
- extensions auto‑installées  
- mode “Fluidité MAX”

---

🟧 3. mint22-gaming-optimize.sh
Optimisation gaming :  
- Mesa optimisée  
- Proton GE auto‑install  
- Kernel tweaks gaming  
- Optimisation GPU AMD/NVIDIA  
- Mode “FPS‑OPS”

---

🟧 4. mint22-dev-environment.sh
Environnement développeur complet :  
- Node, Python, Docker, Git  
- outils CLI modernes  
- configuration automatique  
- mode “Dev‑OPS Mint”

---

🟧 5. mint22-media-pro.sh
Suite multimédia avancée :  
- codecs pro  
- optimisation audio  
- presets OBS  
- mode “Studio‑OPS”

---

🟧 6. mint22-system-cleaner.sh
Nettoyage profond :  
- purge caches  
- rotation logs  
- suppression paquets orphelins  
- mode “Maintenance OPS”

---

🟩 Conclusion

MintSCRIPTS devient progressivement une véritable plateforme d’optimisation Linux Mint 22, modulaire, immersive et professionnelle.

Tu disposes déjà de :

- un banner.sh immersif  
- un script système complet  
- un script multimédia avancé  

Et la suite arrive avec une architecture OPS, modulaire, évolutive et stylisée.

---
