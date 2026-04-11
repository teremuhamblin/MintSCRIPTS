# 📘 CHANGELOG
## MintSCRIPTS
>Historique des modifications, améliorations et évolutions du projet.

---

## [1.0.0] — 2026-04-11
### Ajouté
- Ajout du script `mint22-system-security-optimize.sh`
  - Durcissement UFW, Fail2ban, SSH
  - Optimisations sysctl (réseau, mémoire, I/O)
  - Nettoyage automatique et maintenance
  - Logs tactiques et vérifications strictes

- Ajout du script `mint22-desktop-media-custom.sh`
  - Installation codecs & outils multimédia
  - Optimisation PipeWire / PulseAudio
  - Personnalisation Cinnamon (dconf)
  - Thèmes, icônes, ergonomie, raccourcis

- Ajout du module `banner.sh`
  - Animation radar
  - Fade-in / fade-out ASCII
  - Mode furtif & mode tactique (beep)
  - Intégration modulaire EBrigade OS V2

### Structure
- Création de l’arborescence :
scripts/
modules/
logs/
config/

### Documentation
- Création du README.md complet

---

## [1.1.0] — Prévu
### À venir
- TUI complet (gum / whiptail / fzf)
- Système de plugins
- Mode “ALERTE ROUGE”
- Module gaming (Mesa, Proton, kernel tweaks)
- Module réseau avancé
- Module développeur (Node, Python, Docker)
