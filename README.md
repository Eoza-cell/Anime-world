# ANIME WORLD — Simulateur de vie anime (prototype 0.3)

Anime World devient un simulateur de vie et d'aventure textuel, illustré progressivement, jouable hors ligne.

## Nouvelle direction
- Monde de fantasy original, progression libre et décisions personnelles.
- Narration chronologique : chaque action fait avancer l'horloge du jeu.
- Durées différentes : discuter (20 min), manger (30 min), étudier ou s'entraîner (2 h), mission (4 h), voyage (3 h), dormir (8 h).
- Évolution quotidienne : récupération, événements et occasions générés localement.
- Caractéristiques, expérience, niveaux, argent, réputation, inventaire et personnages rencontrés.
- Narrateur IA local basé sur llama.cpp et un modèle GGUF compact, avec dialogues libres et contexte du monde.
- Le modèle Qwen2.5-0.5B-Instruct quantifié Q3_K_S est intégré à l'APK (environ 338 Mo supplémentaires) pour jouer hors ligne après installation.
- Création du personnage : 6 origines, 8 voies, 9 affinités, 7 tempéraments et 6 objectifs, enregistrés localement.
- Galerie illustrée avec personnages animés image par image et quatre décors originaux, intégrés sans téléchargement réseau.
- Activités supplémentaires : cours, marché, guilde, méditation, artisanat, rencontres et voyages vers plusieurs destinations.
- Sauvegarde locale des choix du personnage, de l'inventaire, des relations et de la progression.

## Ressources visuelles
Les illustrations originales sont stockées dans `assets/` : portraits WebP, quatre poses animées du héros, scènes de temple et un GIF de prévisualisation. Dans l'application, le personnage est animé image par image avec des textures WebP pour une meilleure compatibilité avec Godot Android.

## Tester sur Android
1. Ouvrir **Actions** dans le dépôt.
2. Sélectionner **Build Anime World APK**.
3. Attendre la fin de la compilation, puis télécharger l'artefact `AnimeWorld-Android-APK`.
4. Décompresser l'archive et installer `Android/AnimeWorld-debug.apk`.

## État du prototype
Cette version ajoute une interface de conversation IA locale. Le moteur natif llama.cpp est compilé pour Android ARM64 par GitHub Actions et le modèle GGUF est intégré à l'APK. La génération réelle doit être validée sur un téléphone compatible. Les illustrations originales, portraits, relations approfondies, carte du monde et systèmes de factions sont les prochaines étapes. Le résultat doit encore être testé sur un vrai téléphone.

Projet Godot 4.3. Aucun compte, serveur ou accès Internet n'est requis pendant le jeu.
