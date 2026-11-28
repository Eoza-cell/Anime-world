# Anime World — Prototype 0.1

Prototype Godot 4 d'un RPG 2D hors ligne.

## Contenu
- Déplacement avec joystick virtuel (tactile et souris)
- Caméra qui suit le joueur
- Monde de démonstration avec sentier et arbres
- Ennemi qui poursuit le joueur et peut infliger des dégâts
- Attaque au bouton
- Barre de vie
- Sauvegarde locale

## Compiler automatiquement un APK avec GitHub Actions

1. Ouvrir l'onglet **Actions** du dépôt.
2. Choisir **Build Anime World APK**, puis **Run workflow**. Un envoi sur `main` déclenche aussi une compilation.
3. Attendre la fin du workflow. Si la compilation réussit, ouvrir son exécution et télécharger l'artefact `AnimeWorld-Android-APK`.
4. Décompresser l'artefact et installer `AnimeWorld-debug.apk` sur le téléphone.

Le workflow utilise Godot 4.3, les modèles d'export correspondants, Android SDK et l'action GitHub `firebelley/godot-export`. Il produit un APK de débogage pour les essais, pas une version signée pour une publication sur Play Store.

## Ouvrir localement
1. Décompresser le projet.
2. Ouvrir Godot 4.3 ou une version compatible et importer `project.godot`.
3. Lancer le projet avec Play.

## Limites de cette première version
Les personnages sont dessinés provisoirement par code : ce ne sont pas encore des sprites manhua animés. Le monde est une zone de test, pas encore un continent complet. Les collisions du décor, les menus complets, les quêtes et les animations seront ajoutés dans les prochaines versions.
