---
name: doc
description: >-
  Produire un document PDF ou une présentation propre et professionnelle : note, spec, rapport,
  compte rendu, étude, slides, deck, pitch. À utiliser dès que l'utilisateur demande un PDF, un
  document à envoyer ou imprimer, ou des slides. Thèmes : Eduvia, Qumul, Studio 4S, Arthur (perso). Pas pour les documents
  officiels générés par une application (factures, attestations), ni pour un simple message.
---

# Doc

Tu écris du Markdown, `render.ts` fait la mise en page : un PDF, ou une présentation avec `format: slides`. Pars d'un exemple de `examples/` : un document par thème, et `slides.md`. Le style vit dans le thème : jamais de HTML ni de CSS dans le document.

| Thème | Pour |
|---|---|
| `eduvia` | Eduvia : produit, équipe, CFA |
| `qumul` | Qumul : commerçants, villes, équipe |
| `studio4s` | La société Studio 4S et ses projets sans marque propre |
| `arthur` | Documents personnels d'Arthur |

Le projet donne le thème. S'il n'en a pas (NS. CAPITAL, par exemple), prends `arthur` et dis-le.

## 1. Le fond d'abord

- Pour qui, et ce que cette personne doit savoir ou décider après lecture. Une section qui n'y sert pas saute.
- La réponse en premier : `summary` dit l'essentiel à quelqu'un qui ne lira que ça.
- Le document se comprend sans la conversation. Mots du lecteur, phrases courtes, sigles expliqués.
- Chaque chiffre vient d'une source vérifiée. Ce qui est décidé, proposé ou ouvert se distingue.
- Pas de nom réel d'apprenant ou de client si le document sort de l'équipe.

## 2. Écrire

Fichier de travail hors du dépôt. En-tête YAML :

```yaml
---
theme: eduvia
type: Note de cadrage        # petite ligne au-dessus du titre
title: Un titre qui dit l'idée
short: Titre court           # pied de page
lead: Une phrase, l'idée principale.
facts: { Date: 26 décembre 2026, Pour: Équipe produit }   # 2 à 4, courts
summary: |                   # page « En bref », en Markdown, avec son titre ##
  ## En bref
  …
cover: false                 # moins de 4 pages : en-tête simple, sans couverture ni sommaire
toc: false                   # couverture sans sommaire, pour un document court
numbered: false              # sections sans numéro
---
```

`##` = section (numérotée, au sommaire), `###` = sous-titre. Tableaux, listes, images et code s'écrivent en Markdown normal ; une image seule sur sa ligne prend son texte alternatif comme légende.

| Besoin | Écriture |
|---|---|
| Chiffres clés | `:::stats`, une ligne `- 42 · ce que c'est` par chiffre (2 à 4), `:::` |
| Encadré | `:::note Titre`, `:::attention Titre` ou `:::decision Titre`, le texte, `:::end` |
| Deux colonnes | `:::columns`, `:::column` … `:::` pour chacune, `:::` |
| Garder ensemble | `:::keep` … `:::` |
| Statut | `:warning[Ouvert]`, aussi `success`, `info`, `danger`, `neutral`, `primary` |
| Saut de page | `\page` |

Schéma et graphique, légende sur la première ligne :

````
```d2 Le dossier part à l'OPCO une fois signé.
cfa: "CFA"
opco: "OPCO" { class: focus }
cfa -> opco: "dossier"
```
```chart Tâches en retard par semaine.
height: 210
xAxis: { type: category, boundaryGap: false, data: [S1, S2, S3] }
yAxis: { type: value }
series: [{ name: En retard, type: line, data: [12, 8, 3] }]
```
````

- D2 : 3 à 7 boîtes, `class: focus` pour la seule qui compte, `class: soft` pour le contexte.
- `chart` prend une option ECharts en YAML. Le thème donne couleurs et polices ; gris partout, la couleur vive sur ce qu'il faut voir.
- Un tableau pour comparer, un graphique pour une évolution ou une répartition, un schéma pour un lien. Rien deux fois.
- Encadrés rares : un ou deux par document. Pas d'encadré dans un encadré.

### Présentation

`format: slides` dans l'en-tête, puis :

- `# Titre` : diapo de partie, sur fond sombre. `## Titre` : une diapo. Un `##` seul, ou suivi d'une phrase, devient une diapo « phrase », en grand.
- Mêmes blocs que pour un document. `summary`, `toc`, `cover` et `\page` n'y servent pas.
- Une idée par diapo, et le titre la dit : « Le taux monte chaque mois », pas « Taux de réponse ». Trois à cinq lignes au plus. Trop plein : deux diapos, jamais un texte plus petit.
- Varie : chiffres, graphique, schéma, phrase. Trois listes de suite, c'est un document.
- Sortie : un fichier HTML autonome à projeter (flèches ou clic, `F` pour le plein écran) et le même en PDF à envoyer.

## 3. Rendre et regarder

```bash
~/.claude/skills/doc/render.ts note.md ~/Downloads/note.pdf
```

La sortie donne `apercu` (une image par page), `deborde` (contenu trop large) et `pagesPeuRemplies`.

Ouvre **chaque** page et corrige : page presque vide, titre seul en bas, tableau tassé, schéma illisible, légende qui répète le texte. Un défaut de contenu se règle dans le Markdown (couper, déplacer, `\page`) ; un défaut qui reviendrait dans tout document se règle dans `base.css` ou le thème. Recommence jusqu'à ce que tout soit propre.

## 4. Livrer

Le chemin du PDF (et du HTML pour une présentation), le nombre de pages, et ce que tu as décidé ou ajouté au-delà de la demande. Garde le Markdown à côté pour les retouches.

## Ajouter un thème

Copie le thème le plus proche dans `themes/` et reprends la charte de la marque, sans rien inventer :

- `theme.yml` : nom, polices (dans `fonts/`), couleurs des graphiques, une seule vive.
- `theme.css` : couleurs, taille du logo, place du motif de couverture.
- `logo.svg`, `mark.svg` (grand motif pâle de la couverture), `diagram.d2`.

La mise en page reste dans `base.css`. Ajoute `examples/<thème>.md`, avec des données inventées, et regarde son rendu ainsi que celui de `slides.md` dans ce thème.
