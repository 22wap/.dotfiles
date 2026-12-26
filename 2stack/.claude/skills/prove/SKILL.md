---
name: prove
description: >-
  Prouver qu'un changement marche en l'utilisant pour de vrai, avant de dire « c'est fini ».
  À utiliser dès qu'un travail change ce qu'un utilisateur voit ou fait (écran, formulaire,
  parcours, commande, mail, document produit), ou sur « prove », « teste vraiment », « t'as
  testé ? », « ça marche pas ». Pas pour un renommage, une doc ou un changement sans effet visible.
---

# Prove

Des tests verts, un typecheck ou un `curl` en 200 ne prouvent pas qu'une personne peut s'en servir. Sers-t'en comme elle.

Le dépôt a son propre skill de vérification (`verify`, `verify-ui`…) ? Suis-le, et n'utilise ce qui suit que pour ce qu'il ne couvre pas.

## 1. Les mêmes conditions que l'utilisateur

- **Le bon code** : le serveur sert bien ta branche et ta dernière version. Vérifie le port et le worktree, redémarre si besoin.
- **La bonne adresse** : celle que l'utilisateur ouvrira. S'il est sur une autre machine, c'est l'URL Tailscale ou publique, pas `localhost` : l'origine, les cookies et le HTTPS y changent.
- **Le bon compte et les bonnes données** : le rôle concerné, avec des données où le changement se voit. S'il a signalé un cas précis, reprends ce cas.

## 2. Le parcours

Fais-le en entier dans un navigateur, avec de vrais clics et de vraies frappes, depuis l'écran où l'utilisateur commence. Ne modifie jamais la page par script pour qu'une étape passe.

Contrôle à chaque étape :
- le résultat à l'écran, puis ce qui devait changer derrière (donnée enregistrée, mail parti, fichier créé), encore là après rechargement ;
- la console et les requêtes : aucune erreur nouvelle ;
- la capture, que tu regardes vraiment : débordement, espace manquant, texte coupé, page vide, double titre.

Ajoute les cas que ce changement peut casser : vide, erreur, saisie longue, mobile. Pas une matrice complète.

Pas d'écran ? Même principe : lance la vraie commande, ouvre le vrai fichier produit, lis le vrai mail.

## 3. Corriger, puis conclure

Un défaut trouvé se corrige, et seul le parcours touché se rejoue. Un passage propre après la dernière modification suffit : ne relance pas ce qui est déjà vert.

Éteins ce que tu as démarré, sauf si l'utilisateur doit regarder.

Dans la réponse, court :
- ce que tu as fait dans l'app et ce que tu as vu, avec la capture qui compte ;
- l'URL et le compte pour qu'il essaie, si le serveur tourne encore ;
- ce que tu n'as pas pu vérifier, et pourquoi. Sans parcours réel, dis « pas vérifié à l'écran », jamais « ça marche ».
