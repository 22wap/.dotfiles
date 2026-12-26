---
# Exemple, données inventées.
theme: qumul
type: Étude de cas
title: Une boulangerie, 400 cartes en deux mois
short: Boulangerie Martin
lead: Sans application à installer, un client sur trois a gardé la carte dans son téléphone.
facts: { Commerce: Boulangerie Martin, Période: Novembre et décembre }
toc: false
summary: |
  ## En bref
  La carte papier se perdait. La carte dans le téléphone reste, et le client revient plus souvent.
---

## Les résultats

:::stats
- 412 · cartes créées
- 34 % · des clients équipés
- 1,8 · passage par semaine, contre 1,3
:::

```chart Cartes créées chaque semaine.
height: 190
xAxis: { type: category, data: [S45, S46, S47, S48, S49, S50, S51, S52] }
yAxis: { type: value }
grid: { top: 12 }
series: [{ name: Cartes, type: bar, data: [38, 61, 72, 58, 49, 47, 44, 43] }]
```

```d2 Vingt secondes au comptoir.
qr: "Scanner\nle QR code" { class: soft }
wal: "Carte dans\nle Wallet" { class: focus }
tam: "Tampon\nà chaque passage"
cad: "Dixième\ncafé offert"
qr -> wal -> tam -> cad
```

:::note Ce que la gérante en dit
« Les habitués me la montrent avant même de commander. »
:::end
