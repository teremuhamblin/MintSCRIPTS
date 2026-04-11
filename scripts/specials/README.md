🟩 README.md —
# MintSCRIPTS SPECIALS PACKS
>Suite technique de packs avancés pour Linux Mint 22 Cinnamon Edition

---

🛰️ Présentation

Les MintSCRIPTS PACKS sont une collection de modules Bash professionnels, conçus pour transformer Linux Mint 22 Cinnamon en une plateforme :

- plus performante  
- plus sécurisée  
- plus personnalisée  
- plus modulaire  
- plus immersive (style EBrigade OS V2)  

Chaque pack est autonome, sécurisé (set -euo pipefail), loggé dans /var/log/mintscripts/, et peut être exécuté individuellement ou via l’installateur global.

---

🟩 Packs disponibles

---

🟦 1. TechSys Pack — Pack Technique & Système
Script : techsys-pack.sh

🎯 Objectif
Optimiser le système, améliorer les performances, ajouter des dépôts, installer des outils techniques et renforcer la base système.

🧩 Contenu
- Mise à jour & maintenance avancée  
- Dépôts Universe / Multiverse / PPA techniques  
- Optimisations sysctl (BBR, fq, mémoire, SSD)  
- Outils techniques : htop, iotop, btop, strace, lsof, sysstat  
- Outils réseau : nmap, tcpdump, iperf3, dnsutils  
- Optimisation du démarrage  
- Rollback Engine  

▶ Exécution
`bash
sudo ./techsys-pack.sh
`

---

🟦 2. Dev Pack — Environnement Développeur
Script : dev-pack.sh

🎯 Objectif
Installer un environnement complet pour développeurs.

🧩 Contenu
- Git, curl, wget, build-essential  
- Python3 + pip + venv  
- Node.js + npm  
- Docker + docker-compose  
- Outils CLI modernes : ripgrep, fd, jq, httpie  

▶ Exécution
`bash
sudo ./dev-pack.sh
`

---

🟦 3. Gaming Pack — Optimisation Gaming
Script : gaming-pack.sh

🎯 Objectif
Préparer Mint 22 pour le gaming.

🧩 Contenu
- Mesa, Vulkan tools  
- Steam  
- Wine + Winetricks  
- Lutris  
- Optimisations sysctl gaming  

▶ Exécution
`bash
sudo ./gaming-pack.sh
`

---

🟦 4. Network Pack — Réseau Avancé
Script : network-pack.sh

🎯 Objectif
Installer des outils réseau professionnels.

🧩 Contenu
- traceroute  
- iperf3  
- dnsutils  
- tcpdump  
- nmap  
- mtr  
- whois  

▶ Exécution
`bash
sudo ./network-pack.sh
`

---

🟦 5. Graphic Pack Ultimate Edition — Esthétique & Effets Visuels
Script : graphic-pack.sh

🎯 Objectif
Transformer Cinnamon en une interface moderne, immersive et stylisée.

🧩 Contenu
- Thèmes GTK  
- Icônes  
- Curseurs premium  
- Polices modernes  
- Effets visuels avancés  
- Extensions Cinnamon  
- Wallpaper Engine Lite  
- Modes spéciaux :  
  - --alerte-rouge  
  - --furtif  
  - --rollback  

▶ Exécution
`bash
sudo ./graphic-pack.sh
`

---

🟦 6. Ultimate Pack — Méta-Pack
Script : ultimate-pack.sh

🎯 Objectif
Exécuter automatiquement tous les packs dans l’ordre optimal.

▶ Exécution
`bash
sudo ./ultimate-pack.sh
`

---

🟦 7. Installateur Global
Script : install.sh

🎯 Objectif
Installer un ou plusieurs packs via une seule commande.

▶ Exemples
Installer tous les packs :  
`bash
sudo ./install.sh --all
`

Installer seulement le pack développeur :  
`bash
sudo ./install.sh --dev
`

Installer le méta-pack Ultimate :  
`bash
sudo ./install.sh --ultimate
`

---

🟩 Arborescence recommandée

`
MintSCRIPTS/
│
├── scripts/
│   ├── specials/
`

---

🟩 Notes importantes

- Tous les packs sont indépendants et modulaires.  
- Aucun pack ne modifie le système sans logs.  
- Tous les packs sont compatibles Mint 22 Cinnamon.  

---
