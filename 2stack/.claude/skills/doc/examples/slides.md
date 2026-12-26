---
# Exemple, données inventées. Le même fichier marche avec chaque thème : change `theme`.
format: slides
theme: eduvia
type: Comité produit
title: Moins de relances, plus de réponses
short: Questionnaires de satisfaction
lead: Ce que trois mois de questionnaires nous ont appris, et ce qu'on change en janvier.
facts: { Date: 12 janvier 2027, Présenté par: Équipe produit }
---

## Deux tiers des questionnaires reçoivent une réponse

:::stats
- 65 % · de réponses en novembre
- +24 pts · depuis septembre
- 48 % · côté entreprises, le point faible
:::

## Le taux de réponse monte chaque mois

```chart Taux de réponse aux questionnaires, en %.
xAxis: { type: category, data: [Juin, Juillet, Août, Septembre, Octobre, Novembre] }
yAxis: { type: value, max: 80 }
grid: { top: 20 }
series:
  - { name: Réponses, type: line, data: [38, 36, 35, 41, 52, 65], areaStyle: { opacity: 0.08 } }
```

# Pourquoi les entreprises ne répondent pas

## Le lien se perd dans un mail de trois pages

Celles qui ouvrent le questionnaire vont presque toujours au bout.

## Un clic doit suffire

```d2
mail: "Mail court\ndeux lignes" { class: soft }
q: "Questionnaire\nun clic" { class: focus }
rep: "Réponse"
preuve: "Preuve\nd'audit"
mail -> q -> rep -> preuve
```

## Ce qu'on garde, ce qu'on change

:::columns
:::column
### On garde
- La relance automatique
- Deux relances au maximum
- Jamais le week-end
:::
:::column
### On change
- Un mail de deux lignes
- Un lien par personne
- Un suivi par campus
:::
:::

## Trois étapes d'ici mars

| Quand | Quoi | Statut |
|---|---|---|
| Janvier | Mail court pour les entreprises | :info[Test prévu] |
| Février | Relance par SMS | :warning[À chiffrer] |
| Mars | Tableau de suivi par campus | :neutral[Prévu] |

:::decision À valider aujourd'hui
Lancer le test du mail court sur deux campus dès lundi.
:::end
