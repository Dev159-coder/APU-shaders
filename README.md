# APU Shader - 3 profils

Profils conçus pour Intel UHD Graphics 630 et ciblant Iris avec Minecraft 1.21.1 à 26.4.1. Les shaders utilisent GLSL 1.20 et évitent les identifiants de blocs spécifiques aux versions. La compatibilité en jeu doit être vérifiée avec les versions d'Iris et de Minecraft utilisées.

- **APU-Lite** : charge graphique minimale, pour les grosses bases et les serveurs.
- **APU-Normal** : effets équilibrés pour jouer au quotidien.
- **APU-Max** : ciel et effets visuels renforcés ; ombres plafonnées à 1024 pour l'UHD 630.

## Installation

Pour chaque profil, crée une archive ZIP dont la racine contient directement le dossier `shaders/` (ne zippe pas le dépôt entier), puis place l'archive dans `.minecraft/shaderpacks`.

Réglages de départ : distance de rendu 6, simulation 5, Chunk Builder Threaded, mémoire allouée 4096 Mo.
