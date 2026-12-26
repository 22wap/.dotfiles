---
# Exemple, données inventées.
theme: eduvia
type: Note produit
title: Les CFA relancent deux fois moins
short: Relances automatiques
lead: Après un trimestre, la relance automatique a remplacé la moitié des appels.
facts: { Date: 12 janvier 2027, Pour: Équipe produit, Statut: Bilan }
toc: false
summary: |
  ## En bref
  Les dossiers incomplets se règlent plus vite, et presque sans appel.

  **Ce qui marche.** La première relance suffit dans deux cas sur trois.

  **Ce qui reste à faire.** Les entreprises répondent encore peu.
---

## Ce qui a changé

La relance part seule trois jours après une demande restée sans réponse.

:::stats
- 52 % · d'appels en moins
- 4,2 jours · pour compléter un dossier, contre 9
- 2 sur 3 · réglés dès la première relance
:::

```chart Appels de relance par semaine.
xAxis: { type: category, boundaryGap: false, data: [S40, S42, S44, S46, S48, S50] }
yAxis: { type: value }
series: [{ name: Appels, type: line, data: [120, 112, 96, 78, 64, 58], areaStyle: { opacity: 0.08 } }]
```

```d2 Une personne n'intervient qu'en dernier recours.
dem: "Demande" { class: soft }
r1: "Relance 1\nà 3 jours" { class: focus }
r2: "Relance 2\nà 7 jours"
app: "Appel"
dem -> r1 -> r2 -> app
```

## Ce qui reste à régler

| Sujet | Constat | Suite |
|---|---|---|
| Entreprises | 48 % de réponses | :info[Test en janvier] |
| Relance par SMS | Demandée par trois CFA | :warning[À chiffrer] |
| Week-end | Aucune relance envoyée | :success[Réglé] |

:::decision Deux relances au maximum
Au-delà, le dossier revient à son gestionnaire.
:::end
