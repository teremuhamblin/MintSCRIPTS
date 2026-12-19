<div align="center">

# 🌿 MintSCRIPTS

### ⚡ Optimise. 🎨 Personnalise. 🛡️ Domine Mint 22.

*Suite de scripts Bash pour optimiser, sécuriser et personnaliser **Linux Mint 22 Cinnamon***

<br>

---

![Linux Mint](https://img.shields.io/badge/Linux%20Mint-22%20Cinnamon-87CF3E?style=for-the-badge&logo=linuxmint&logoColor=white)
![Ubuntu](https://img.shields.io/badge/Base-Ubuntu%2024.04-E95420?style=for-the-badge&logo=ubuntu&logoColor=white)

![Bash](https://img.shields.io/badge/Bash-5%2B-87CF3E?style=for-the-badge&logo=gnubash&logoColor=white)
![Security](https://img.shields.io/badge/S%C3%A9curit%C3%A9-Hardened-critical?style=for-the-badge&logo=letsencrypt&logoColor=white)

![License](https://img.shields.io/github/license/teremuhamblin/MintSCRIPTS?style=flat-square&color=blue)
![Stars](https://img.shields.io/github/stars/teremuhamblin/MintSCRIPTS?style=flat-square&color=yellow)
![Last commit](https://img.shields.io/github/last-commit/teremuhamblin/MintSCRIPTS?style=flat-square&color=success)
![Issues](https://img.shields.io/github/issues/teremuhamblin/MintSCRIPTS?style=flat-square&color=orange)
![PRs welcome](https://img.shields.io/badge/PRs-welcome-brightgreen?style=flat-square)
![X11](https://img.shields.io/badge/X11-%E2%9C%94-informational?style=flat-square)
![Wayland](https://img.shields.io/badge/Wayland-%E2%9C%94-informational?style=flat-square)

---

[🛰️ Présentation](#️-présentation) •
[📦 Contenu](#-contenu-du-projet) •
[⚙️ Installation](#️-installation) •
[🚀 Utilisation](#-utilisation) •
[🔒 Sécurité](#-sécurité) •
[🛠️ Roadmap](#️-roadmap)

</div>

---

## 🛰️ Présentation

> **MintSCRIPTS** est une collection de scripts Bash hautement optimisés, pensés pour **Linux Mint 22 Cinnamon** (base Ubuntu 24.04).

| Axe | Description |
|---|---|
| ⚡ **Performance** | Optimisation réelle et mesurable du système |
| 🛡️ **Sécurité** | Durcissement et hardening |
| 🖥️ **Fluidité** | Cinnamon réactif et léger |
| 🎬 **Multimédia** | Codecs, audio PipeWire/PulseAudio |
| 🎨 **Personnalisation** | Thèmes, icônes, polices, extensions |
| 🤖 **Automatisation** | Tâches courantes et maintenance |

```text
✔ Standards Bash 2025-2026
✔ set -euo pipefail · sandbox · modules · logs couleur · vérifications
✔ Architecture propre et modulaire
```

---

## 🎯 Objectifs du projet

- 🧰 Fournir une suite de scripts **professionnels, fiables et reproductibles**
- 📈 Offrir une optimisation **réelle, mesurable et durable**
- 🎨 Proposer une personnalisation **immersive, élégante et modulaire**
- 🔐 Améliorer la sécurité **sans sacrifier la simplicité**
- 🖲️ Créer une base solide pour un **futur TUI complet** (style EBrigade)

---

## 🗺️ Vue d'ensemble

```mermaid
flowchart LR
    U([👤 Utilisateur]) --> S1[🛡️ SECURITE-OPTIMISATION.sh]
    U --> S2[🎬 MULTIMEDIA.sh]
    U --> S3[📡 ANIMATION.sh]
    S1 --> C{{🔍 Vérifications<br/>root · réseau · dépendances}}
    S2 --> C
    C --> L[📜 Logs couleur]
    C --> R[(⚙️ Système Mint 22)]
    S3 -.module visuel.-> S1
    S3 -.module visuel.-> S2
    classDef sec fill:#e74c3c,color:#fff,stroke:#c0392b;
    classDef mm fill:#3498db,color:#fff,stroke:#2980b9;
    classDef an fill:#9b59b6,color:#fff,stroke:#8e44ad;
    class S1 sec
    class S2 mm
    class S3 an
```

---

## 📦 Contenu du projet

### 🛡️ 1. `SECURITE-OPTIMISATION.sh`
> Durcissement et optimisation système avancés

- 🔥 Firewall **UFW** + règles renforcées
- 🚫 **Fail2ban** configuré
- 🔑 Hardening **SSH**
- 📓 Optimisation **journald**
- 🧹 Désactivation des services inutiles
- 🧠 Optimisations **sysctl** (réseau, mémoire, I/O)
- ♻️ Nettoyage et maintenance automatique
- ✅ Vérifications root, réseau, dépendances
- 🎨 Logs couleur et sortie structurée

### 🎬 2. `MULTIMEDIA.sh`
> Personnalisation et multimédia

- 🎞️ Installation des codecs et outils multimédia
- 🔊 Optimisation **PipeWire** et PulseAudio
- 🖌️ Personnalisation Cinnamon (**dconf**)
- 🎭 Thèmes, icônes, polices, extensions
- 🚀 Fluidité du bureau
- ⌨️ Raccourcis clavier et ergonomie
- 📜 Vérifications et logs tactiques

### 📡 3. `ANIMATION.sh` *(module animation)*
> Animation tactique EBrigade OS V2

- 📍 Effet radar
- 🌫️ Fade-in / fade-out ASCII
- 🥷 Mode furtif
- 🔔 Mode ultra-tactique (beep)
- 🧩 Intégration modulaire
- 🔮 Compatible futur TUI

---

## 🧩 Architecture recommandée

```text
MintSCRIPTS/
├── 📁 scripts/
│   ├── 🛡️ SECURITE-OPTIMISATION.sh
│   ├── 🎬 MULTIMEDIA.sh
│   └── 📡 ANIMATION.sh
├── 📁 lib/            # fonctions communes (logs, couleurs, checks)
├── 📁 logs/           # journaux d'exécution
├── 📁 docs/
├── 📄 README.md
└── 📄 LICENSE
```

```mermaid
flowchart TD
    A[▶️ Lancement] --> B{root ?}
    B -- non --> X[❌ Arrêt]
    B -- oui --> C{Réseau OK ?}
    C -- non --> X
    C -- oui --> D[📦 Dépendances]
    D --> E[⚙️ Exécution des modules]
    E --> F[📜 Logs]
    F --> G[✅ Terminé]
```

---

## ⚙️ Installation

```bash
git clone https://github.com/teremuhamblin/MintSCRIPTS.git
cd MintSCRIPTS/scripts
chmod +x *.sh
```

---

## 🚀 Utilisation

| Objectif | Commande |
|---|---|
| 🛡️ Optimisation et sécurité | `sudo ./SECURITE-OPTIMISATION.sh` |
| 🎬 Personnalisation et multimédia | `sudo ./MULTIMEDIA.sh` |
| 📡 Animation tactique | `./ANIMATION.sh` |

> 💡 Lisez toujours un script avant de l'exécuter avec `sudo`.

---

## 🧪 Compatibilité

| Élément | Support |
|---|---|
| 🌿 Linux Mint 22 Cinnamon | ✅ |
| 🟠 Systèmes basés sur Ubuntu 24.04 | ✅ |
| 🐚 Bash 5+ | ✅ |
| 🖼️ X11 | ✅ |
| 🌊 Wayland | ✅ |

---

## 🔒 Sécurité

- 🧱 Vérifications strictes (`set -euo pipefail`)
- 📦 Validation des paquets
- 📜 Logs détaillés
- ⛔ Aucune action dangereuse sans contrôle préalable
- 🌐 Aucun téléchargement externe non vérifié

---

## 🛠️ Roadmap

```mermaid
gantt
    title Feuille de route MintSCRIPTS
    dateFormat  YYYY-MM-DD
    section Interface
    TUI complet (gum/whiptail/fzf) :active, t1, 2027-01-01, 60d
    Mode ALERTE ROUGE              :t2, after t1, 20d
    section Extensibilité
    Système de plugins             :t3, 2027-02-01, 45d
    Module développeur             :t4, after t3, 30d
    section Modules
    Optimisation gaming            :t5, 2027-03-01, 40d
    Module réseau avancé           :t6, after t5, 30d
```

- [ ] 🖲️ TUI complet (gum / whiptail / fzf)
- [ ] 🔌 Système de plugins
- [ ] 🚨 Mode « ALERTE ROUGE »
- [ ] 🎮 Optimisation gaming (Mesa, Proton, kernel tweaks)
- [ ] 🌐 Module réseau avancé
- [ ] 👨‍💻 Module développeur (Node, Python, Docker…)

---

## 🤝 Contributions

Les contributions sont les bienvenues :

- 🔀 Pull requests
- 💡 Suggestions
- 🧩 Modules additionnels
- ⚡ Améliorations de performances

---

## 📜 Licence

Projet libre et ouvert : vous pouvez l'utiliser, le modifier et le redistribuer.

---

<div align="center">

### 🌿 MintSCRIPTS
**Optimise. Personnalise. Domine Mint 22.**

⭐ *Un petit coup d'étoile fait toujours plaisir !*

</div>
