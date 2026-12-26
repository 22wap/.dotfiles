---
name: video
description: >-
  Produire un teaser ou une courte vidéo animée aux couleurs d'une marque (Eduvia, Qumul,
  Studio 4S, Arthur) : lancement, annonce de fonctionnalité, vidéo pour les réseaux. À utiliser dès
  que l'utilisateur demande un teaser, un trailer, une vidéo ou du motion design. Pas pour un tuto
  d'écran Eduvia (`tools/motion` dans son dépôt), ni pour une animation d'interface.
---

# Vidéo

HTML animé avec GSAP, filmé image par image par HyperFrames. `video.ts` prépare le projet, contrôle et rend. Les thèmes sont ceux du skill `doc`.

## 1. L'idée avant l'image

- Une seule idée. Écris-la en une phrase, puis l'histoire en 4 à 6 plans : problème, produit, preuve, signature. 12 à 20 secondes.
- Cherche l'image propre à la marque : ce que son produit fait vraiment, son logo, sa matière. Exemple : la carte Qumul se remplit, sa vague envahit l'écran, l'écran devient le Q du logo.
- Montre le vrai produit. Relis ses composants et ses mesures, reprends ses données fictives. Rien d'inventé : ni écran, ni chiffre, ni témoignage.
- Reprends les mots de la marque (charte, site). Un titre par plan, sept mots au plus.

## 2. Écrire

```bash
~/.claude/skills/video/video.ts new <dossier> <eduvia|qumul|studio4s|arthur>
```

Travaille hors du dépôt. Le départ (`index.html`) se rend tel quel : garde sa structure, remplace ses plans. Une `section.clip` par plan, avec `data-start` et `data-duration` ; une seule timeline GSAP en pause, dans `window.__timelines["main"]`.

- **Première image pleine** : c'est la vignette sur les réseaux.
- **Un mouvement à la fois**, qui porte une information. Entrée `expo.out` (0,5 à 0,9 s), caméra `power3.inOut` (environ 1 s), sortie `power3.in` (0,4 s). Rien ne tourne en boucle.
- **Le temps de lire** : un titre reste au moins 1,5 s une fois posé.
- **Les plans se raccordent** : un élément du plan devient le suivant. Pas de fondu au noir.
- **Accélère** une répétition (six tampons : 0,7 s, 0,5 s, puis 0,3 s), puis laisse respirer.
- **Tout est déterministe** : ni hasard, ni date, ni réseau, ni transition CSS.
- **Sons** dans `assets/sfx/`, posés sur l'image exacte. Vérifie où tombe l'attaque du fichier et décale `data-media-start`. Peu, et jamais deux fois le même effet voyant.

Exemple complet : `~/2brain/projects/fidelite/teaser-qumul/index.html` (carte, caméra, raccord dans le logo).

## 3. Contrôler, regarder

```bash
video.ts check <dossier>                  # zéro erreur
video.ts render <dossier> film.mp4 draft  # rapide, pour itérer ; sans draft pour la version finale
video.ts planche film.mp4 11.4 14.6       # 24 images d'un passage
```

Ouvre la planche complète, puis une planche serrée sur chaque raccord. Cherche : texte coupé, élément qui saute, image vide, plan trop court, deux titres ensemble. L'avertissement `nested_structure_needs_subcomposition` est sans effet. Recommence jusqu'à ce que tout soit propre, puis rends en qualité finale.

Le son ne s'entend pas depuis ici : contrôle son niveau (`ffmpeg -i film.mp4 -af ebur128 -f null -`, entre -24 et -16 LUFS) et dis-le à la livraison.

## 4. Livrer

Le film, sa durée, l'idée en une phrase, et ce qui reste à vérifier à l'oreille. Garde le dossier du projet pour les retouches.
