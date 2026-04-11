# 🤝 CONTRIBUTING — MintSCRIPTS
Merci de votre intérêt pour l’amélioration de MintSCRIPTS.  
Ce projet vise la qualité, la modularité et la sécurité.

---

## 🧭 Principes
- Code propre, lisible, commenté
- Scripts Bash modernes (2025–2026)
- Architecture modulaire
- Sécurité prioritaire
- Contributions testées et reproductibles

---

## 🛠️ Comment contribuer

### 1. Fork du projet
`
git fork https://github.com/<user>/MintSCRIPTS
`

2. Créer une branche dédiée
`
git checkout -b feature/nom-de-la-fonction
`

3. Respecter les standards Bash
- set -euo pipefail
- quoting strict
- pas de backticks
- pas de subshells inutiles
- fonctions nommées clairement
- logs structurés

4. Tester avant de proposer
- Test sur Linux Mint 22 Cinnamon
- Test en VM ou container
- Vérification des dépendances
- Vérification des permissions
- Vérification des logs

5. Soumettre une Pull Request
Inclure :
- description claire
- justification technique
- captures/logs si nécessaire
- impact sur la sécurité ou les performances

---

📦 Types de contributions acceptées
- nouveaux modules (sécurité, multimédia, réseau, dev…)
- améliorations de performance
- améliorations de sécurité
- corrections de bugs
- documentation
- optimisation du TUI
- extensions pour Cinnamon

---

🚫 Contributions refusées
- scripts dangereux ou non testés
- commandes destructrices
- téléchargements non sécurisés
- code obfusqué
- dépendances douteuses

---

🟩 Style de code
- indentation 2 espaces
- fonctions en snake_case
- variables en MAJUSCULES
- logs colorés (vert/rouge/jaune)
- messages courts, tactiques, explicites

---

🧪 Tests recommandés
- shellcheck
- bashate
- test manuel sur Mint 22
- test en mode root et non-root

---

🎖️ Merci
Chaque contribution améliore MintSCRIPTS et renforce l’écosystème Linux Mint.
`

---


