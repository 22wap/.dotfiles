---
name: 2brain
description: >-
  Mémoire persistante d'Arthur (~/2brain, Obsidian-compatible, partagée par tous ses agents).
  À utiliser au démarrage de session, et dès qu'il parle de sa mémoire, de ce qu'on a fait,
  de quelqu'un (Stani, Yanis, un client, sa famille…), de lui, d'un projet nommé (Eduvia, NS. CAPITAL,
  2fleet, dotfiles…), d'une décision, d'une anecdote, d'une note ou d'un rapport à garder.
---

# 2brain

Le contrat qui fait foi est **`~/2brain/START.md`**. Cette skill n'ajoute que des recettes pratiques.

## Lire
1. `~/2brain/START.md`, puis `profile/arthur.md` + `profile/preferences.md`, puis `index.md`.
2. Projet actif : `projects/<slug>.md`. Le slug : `python3 ~/2brain/_meta/scripts/project.py` (dépôt git puis dossier courant, d'après `remote:` / `cwd:` des hubs) ou un alias (`rg -il '<alias>' ~/2brain/index.md`). Lire « Où on en est » d'abord.
3. **Une personne, un projet, une chose** : `python3 ~/2brain/_meta/scripts/brain.py show <nom> [mots]` affiche la fiche et les sessions, dailies et réunions qui en parlent (prénom, alias ou faute de frappe). `brain.py people` liste les gens.
4. Chercher (RAG local `qmd` d'abord, puis `rg`) :
   - **MCP `qmd`** (actif dans OMP tous profils et Antigravity) : outils `query` (sous-requêtes `lex` / `vec` / `hyde`, `collections`, `filter` sur le frontmatter), `get` (supporte `:from:count`), `multi_get`, `status`, `metadata`.
   - **CLI `qmd`** :
     - `qmd search "<mots>" -c entities` (BM25 instantané) / `-c decisions` / `-c notes` / `-c sessions` ;
     - `qmd vsearch "<question>"` (sémantique local par vecteurs) ;
     - `qmd query "<question>"` (hybride BM25 + vecteurs + reranker local) ;
     - `qmd get "qmd://<collection>/<chemin>"` pour lire la fiche complète.
   - Collections disponibles : `decisions`, `notes`, `entities`, `projects`, `maps`, `journal`, `sessions`, `sources`, plus `drive-arthur`, `drive-pro`, `drive-divers` (cache texte du Drive Seafile sur `2serv-1`, **hors `secrets/`**).
   - Fallback exact : `rg -n '<mot>' ~/2brain --glob '!raw/**'`, `rg -l '\[\[<slug>\]\]' ~/2brain`.

## Écrire (règles : START §2)
- **Épisode de fin de session**, un nouveau fichier jamais modifié ensuite :
  `python3 ~/2brain/_meta/scripts/session.py new --agent <agent> [--title "…"]` crée le fichier depuis le gabarit et affiche son chemin ; le compléter (« Arthur et les gens » : ce qu'il a dit de lui ou des autres, avec ses mots).
- **Décision** : `decisions/YYYY-MM-DD-<slug>.md` (gabarit `decision`), à lier depuis le hub du projet.
- **Fait durable** : une ligne `- YYYY-MM-DD — …` sous `## Observations` de l'entité ou du hub, et mise à jour de `updated:`.
- **Quelqu'un ou Arthur lui-même** : tout de suite, `brain.py add <nom|arthur> histoire|moment|savoir|fait "<texte>"` ; une anecdote garde ses détails. Nouvelle personne : `brain.py new "<Prénom Nom>" "<qui c'est, lien avec Arthur>" --alias <pseudo>`.
- **Piège** propre à son installation et impossible à deviner : `brain.py add <chose> repere "…"`. `lessons/` est fermé.
- **Nouveau dépôt ou dossier d'un projet** : l'ajouter au `cwd:` (globs) ou au `remote:` du hub.
- **Nouvelle note** : copier le gabarit `_meta/templates/<type>.md`, slug ASCII unique, lier la première mention de chaque entité `[[slug]]`.
- **Interdits** :
  - modifier `raw/`, `journal/`, `index.md` (généré) ;
  - déplacer un fichier qui a un lien public Seafile ;
  - y mettre un secret.

## Vérifier
`python3 ~/2brain/_meta/scripts/build-index.py --check` liste les frontmatter invalides, les clés en double, les sessions mal nommées et les liens non résolus. L'index est régénéré automatiquement à chaque commit.
