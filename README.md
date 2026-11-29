# Wasili Auto

Application Flutter (Android) de livraison de pièces auto, interface en arabe (tunisien).

Quatre espaces, choisis à la connexion :

| Espace | Ce qu'il fait |
|---|---|
| **Client** (حريف) | choisit sa voiture, cherche une pièce compatible, panier, commande (garage ou maison), suivi |
| **Magasin** (محل) | prépare les commandes (« حاضرة »), ajoute / modifie / supprime ses pièces, prix et stock |
| **Livreur** (ليفرور) | prend les commandes prêtes, « توصلت » / « رجعت », cash collecté et gains |
| **Admin** | statistiques, toutes les commandes (changer le statut), ajouter / modifier les magasins |

Parcours d'une commande : `placed` (nouvelle) → `ready` (le magasin l'a préparée) → `pickedUp` (le livreur l'a prise) → `delivered` / `returned` (ou `cancelled`).

## Fabriquer l'APK

Automatique : chaque envoi sur GitHub lance `.github/workflows/build-apk.yml`. L'APK est dans l'onglet **Actions** → dernier run → **Artifacts** → `wasili-auto-apk`.

## Mode démo et Firebase

Sans configuration, l'app marche en **mode démo** : tout reste sur le téléphone. Pour partager les données entre téléphones, remplir `FirebaseConfig` dans `lib/config.dart` avec les valeurs de `google-services.json` (application Android `tn.wasili.wasili_auto`), puis publier `firestore.rules` dans la console Firebase.

## Donner le rôle Admin (avec Firebase)

Par sécurité, l'app ne peut pas créer un Admin. Après la première connexion :
console Firebase → Firestore → `users` → créer le document dont l'identifiant est l'UID
(Authentication → Utilisateurs), avec `role = "admin"`, `name`, `phone`.

## À régler avant de publier

- Code Admin (`0000` au départ), frais de livraison et part du livreur : Admin → الإعدادات.
- Remplacer les noms de magasins, `[MARQUE]`, `[RÉF]` et les numéros `+216 00 000 000` de `lib/data/seed.dart`.
- Prochaines étapes : connexion par SMS, règles par rôle, photos des pièces, notifications, carte GPS, paiement en ligne.
