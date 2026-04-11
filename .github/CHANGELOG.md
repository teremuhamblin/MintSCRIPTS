🟩 ROADMAP.md

`markdown

🗺️ ROADMAP — MintSCRIPTS
Plan stratégique d’évolution du projet MintSCRIPTS pour Linux Mint 22 Cinnamon Edition.

---

🎯 Objectif général
Créer la suite de scripts la plus propre, sécurisée, modulaire et performante pour Linux Mint 22, avec une expérience immersive inspirée d’EBrigade OS V2.

---

🟩 Phase 1 — Stabilisation (v1.0.x)

✔ Terminé
- Scripts principaux :
  - mint22-system-security-optimize.sh
  - mint22-desktop-media-custom.sh
  - banner.sh
- Documentation :
  - README.md
  - CHANGELOG.md
  - SECURITY.md
  - CONTRIBUTING.md
- Structure du projet :
  `
  scripts/
  modules/
  logs/
  config/
  .github/
  `

---

🟧 Phase 2 — Améliorations (v1.1.x)

🔄 En cours
- Création d’un TUI complet (gum / whiptail / fzf)
- Ajout d’un système de plugins :
  - modules/network.sh
  - modules/cinnamon.sh
  - modules/media.sh
  - modules/dev.sh
- Mode ALERTE ROUGE (animation + logs + alertes)
- Optimisation avancée Cinnamon :
  - animations
  - gestion mémoire
  - dconf presets
- Ajout d’un module gaming :
  - Mesa optimisée
  - Proton GE auto-install
  - Kernel tweaks

---

🟥 Phase 3 — Expansion (v1.2.x)

🧩 Prévu
- Création d’un installateur global :
  `
  ./install.sh
  `
- Ajout d’un système de configuration centralisé :
  `
  config/mintscripts.conf
  `
- Ajout d’un event bus pour les modules
- Intégration d’un système de logs avancé :
  - rotation
  - niveaux (INFO/WARN/CRIT)
  - export JSON

---

🟦 Phase 4 — Professionnalisation (v2.0.x)

🚀 Objectifs
- Passage à une architecture MintSCRIPTS OS‑like
- TUI complet avec :
  - menus dynamiques
  - modules activables/désactivables
  - thèmes (vert tactique / rouge alerte / bleu diagnostic)
- Ajout d’un mode diagnostic système
- Ajout d’un mode maintenance automatique
- Ajout d’un mode furtif (logs silencieux)

---

🟩 Vision long terme
MintSCRIPTS devient :
- un framework Bash modulaire
- un outil d’optimisation complet pour Linux Mint
- une base pour un futur MintSCRIPTS Desktop Tool (GUI)

---

📌 Mise à jour
La roadmap évolue selon :
- les retours utilisateurs
- les besoins de la communauté
- les avancées Linux Mint 22+
`

---
