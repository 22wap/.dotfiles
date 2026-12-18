---
name: 2brain
description: >-
  Mémoire persistante d'Arthur (~/2brain, Obsidian-compatible, partagée par tous ses agents).
  À utiliser au démarrage de session, et dès qu'il parle de sa mémoire, de ce qu'on a fait,
  de ses projets, d'un projet nommé (Eduvia, NS. CAPITAL, 2fleet, dotfiles…), d'une décision,
  d'une leçon, d'une note ou d'un rapport à garder.
---

# 2brain

Le contrat qui fait foi est **`~/2brain/START.md`**. Cette skill n'ajoute que des recettes pratiques.

## Lire
1. `~/2brain/START.md`, puis `profile/arthur.md` + `profile/preferences.md`, puis `index.md`.
2. Projet actif : `projects/<slug>.md`. Le slug : `python3 ~/2brain/_meta/scripts/project.py` (dépôt git puis dossier courant, d'après `remote:` / `cwd:` des hubs) ou un alias (`rg -il '<alias>' ~/2brain/index.md`). Les leçons du projet sont dans le bloc « Réseau (auto) » du hub.
3. Chercher (RAG local `qmd` d'abord, puis `rg`) :
   - **MCP `qmd`** (actif dans OMP tous profils et Antigravity) : outils `query` (sous-requêtes `lex` / `vec` / `hyde`, `collections`, `filter` sur le frontmatter), `get` (supporte `:from:count`), `multi_get`, `status`, `metadata`.
   - **CLI `qmd`** :
     - `qmd search "<mots>" -c lessons` (BM25 instantané) / `-c decisions` / `-c notes` / `-c sessions` ;
     - `qmd vsearch "<question>"` (sémantique local par vecteurs) ;
     - `qmd query "<question>"` (hybride BM25 + vecteurs + reranker local) ;
     - `qmd get "qmd://<collection>/<chemin>"` pour lire la fiche complète.
   - Collections disponibles : `lessons`, `decisions`, `notes`, `entities`, `projects`, `maps`, `journal`, `sessions`, `sources`, plus `drive-arthur`, `drive-pro`, `drive-divers` (cache texte du Drive Seafile sur `2serv-1`, **hors `secrets/`**).
   - Fallback exact : `rg -n '<mot>' ~/2brain --glob '!raw/**'`, `rg -l '\[\[<slug>\]\]' ~/2brain`.

## Écrire (règles : START §2)
- **Épisode de fin de session**, un nouveau fichier jamais modifié ensuite :
  `python3 ~/2brain/_meta/scripts/session.py new --agent <agent> [--title "…"]` crée le fichier depuis le gabarit et affiche son chemin ; le compléter (une leçon qui a servi se cite dans `## Leçons appliquées`).
- **Décision** : `decisions/YYYY-MM-DD-<slug>.md` (gabarit `decision`), à lier depuis le hub du projet.
- **Fait durable** : une ligne `- YYYY-MM-DD — …` sous `## Observations` de l'entité ou du hub, et mise à jour de `updated:`.
- **Leçon** : consigner le piège dans « Appris / pièges » de la session (le rêve l'intègre en `lessons/` ; une leçon globale passe 7 jours en quarantaine) — ou écrire directement dans `lessons/` si Arthur l'énonce explicitement. Avant une action risquée : `rg -l '^status: active' ~/2brain/lessons | xargs rg -il '<mot>'` (`qmd` n'est rafraîchi que sur 2serv-1 et renvoie aussi les leçons retirées).
- **Nouveau dépôt ou dossier d'un projet** : l'ajouter au `cwd:` (globs) ou au `remote:` du hub.
- **Nouvelle note** : copier le gabarit `_meta/templates/<type>.md`, slug ASCII unique, lier la première mention de chaque entité `[[slug]]`.
- **Interdits** :
  - modifier `raw/`, `journal/`, `index.md` (généré) ;
  - déplacer un fichier qui a un lien public Seafile ;
  - y mettre un secret.

## Vérifier
`python3 ~/2brain/_meta/scripts/build-index.py --check` liste les frontmatter invalides, les clés en double, les sessions mal nommées et les liens non résolus. L'index est régénéré automatiquement à chaque commit.
