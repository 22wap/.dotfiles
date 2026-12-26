---
# Exemple, données inventées.
theme: arthur
type: Étude personnelle
title: Changer d'ordinateur, ou pas encore
short: Choix d'un ordinateur
lead: La machine actuelle tient encore un an. Seule la mémoire est à changer.
facts: { Date: 12 janvier 2027, Budget: 1 500 € }
cover: false
numbered: false
---

## Le constat

Sur une semaine de mesure, la mémoire sature chaque jour, le processeur jamais.

```chart Utilisation maximale sur une semaine, en %.
height: 120
grid: { left: 0, right: 44, top: 4, bottom: 0 }
xAxis: { type: value, show: false, max: 100 }
yAxis: { type: category, inverse: true, data: [Mémoire, Disque, Processeur] }
series:
  - { type: bar, data: [98, { value: 62, itemStyle: { color: "#c3ccd2" } }, { value: 41, itemStyle: { color: "#c3ccd2" } }], label: { show: true, position: right, formatter: "{c} %" } }
```

## Les options

| Option | Prix | Gain |
|---|--:|---|
| Doubler la mémoire | 140 € | Règle le seul blocage mesuré |
| Machine d'occasion | 750 € | Écran et batterie neufs |
| Machine neuve | 1 480 € | Confort, sans besoin réel |

:::decision Doubler la mémoire
Refaire la mesure dans un an avant d'acheter.
:::end
