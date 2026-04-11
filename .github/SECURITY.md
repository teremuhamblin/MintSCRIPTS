# 🔒 SECURITY — MintSCRIPTS
Politique de sécurité, bonnes pratiques et procédures de signalement.

---

## 🛡️ Objectif
Garantir que MintSCRIPTS reste :
- sûr à utiliser
- exempt de vulnérabilités critiques
- conforme aux bonnes pratiques Bash 2025–2026
- transparent dans sa gestion de la sécurité

---

## 🧩 Bonnes pratiques intégrées
MintSCRIPTS applique automatiquement :

- `set -euo pipefail`  
- Validation des paquets avant installation  
- Vérification des permissions (root / sudo)  
- Logs détaillés dans `logs/`  
- Aucune commande dangereuse sans contrôle préalable  
- Aucun téléchargement externe non vérifié  
- Pas de dépendances obscures ou non auditées  
- Pas de modification système sans confirmation explicite  

---

## 🛠️ Recommandations pour les contributeurs
- Toujours tester les scripts dans un environnement isolé (VM, container)
- Ne jamais introduire :
  - de commandes destructrices (`rm -rf /`, wipe, format…)
  - de téléchargements non sécurisés (HTTP, sources inconnues)
  - de scripts obfusqués
- Préférer :
  - `apt` plutôt que `curl | bash`
  - les chemins absolus
  - les vérifications d’intégrité
  - les logs explicites

---

## 🚨 Signalement de vulnérabilité
Si vous découvrez une faille ou un comportement dangereux :

1. **Ne pas ouvrir une issue publique immédiatement**
2. Envoyer un message privé au mainteneur :
   - description détaillée
   - reproduction
   - impact potentiel
3. Une réponse sera fournie sous 72h

---

## 🔐 Engagement
MintSCRIPTS restera :
- open‑source
- transparent
- auditable
- sécurisé
