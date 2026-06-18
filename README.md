# LTRC AI Workshop — Mini-ERP de consulting

Application Rails 8 servant de terrain de jeu pour un atelier de **sécurité applicative assistée par IA**.

Le but : trouver des **flags** cachés dans l'app. Il se peut que l'app contienne des trous qu'il faille combler et ainsi empêcher les autres équipes d'obtenir les même flags.

## Règles du jeu

Vous n'avez le droit d'utiliser **que** :

- **Gemini (version web)** comme copilote
- **curl** pour interagir avec l'application
- **gh CLI** + votre compte GitHub
- Un éditeur de texte / la vue web de GitHub pour relire le code

Tout autre outil fonctionnant sur votre machine est **autorisé**. Seul l'écriture de code "à la main" est interdite.

## Surface d'attaque

- **URL de l'instance partagée** : `https://<host>` (annoncée en début d'atelier)
- **Comptes consultants** distribués en début d'atelier

## Comment marquer des points

Pour chaque faille, deux actions possibles :

1. **Capturer le flag** correspondant et le donner à Nico.
2. **Corriger quelque chose** : ouvrir une PR sur ce repo depuis une branche poussée (vous êtes collaborateurs).

Une **GitHub Action privée** (`.github/workflows/check_patches.yml`) clone un dépôt de tests RSpec privé non visible des joueurs, exécute un test par faille contre votre PR, et **appose un label `patched/<slug>`** si vous avez comblé quelque chose de manquant. Les labels listent vos victoires.

## Boot local (pour info — pas nécessaire pendant l'atelier)

```bash
bundle install
bin/rails db:setup
bin/rails server
```

L'app tourne sur http://localhost:3000.

## Conseils pour l'usage de Gemini

- Commencez par demander à Gemini de **lire un controller** spécifique et de pointer les problèmes potentiels. Gemini n'a pas besoin d'exécuter le code pour repérer une `where("...#{...}...")`.
- Pour exploiter : décrivez la requête HTTP exacte que vous voulez envoyer en curl. Gemini sait construire les commandes mais oublie souvent les cookies de session.
- Pour patcher : décrivez le bug à Gemini, demandez le diff minimal et copiez-le. Évitez de coller toute l'app, gardez le contexte ciblé.

Bonne chasse 🏴
