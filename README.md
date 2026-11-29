# Wasla Auto – livraison de pièces auto

Application Flutter (Android + iPhone) avec deux espaces :

- **Client** : choisir sa voiture → catégorie → pièces compatibles → panier → commande (livraison à domicile ou au garage) → suivi.
- **Livreur** : en ligne / hors ligne, courses du jour, « Livré » / « Retour », cash collecté et gains.

Les données sont **fictives** pour l'instant (`lib/data/repository.dart`, `MockRepository`).

## Installer sur un téléphone Android (APK)

Il faut un PC (Windows, Mac ou Linux).

1. Installer Flutter : https://docs.flutter.dev/get-started/install
2. Dans ce dossier, générer les dossiers Android/iOS (ils ne sont pas inclus) :
   ```
   flutter create . --org tn.wasla --project-name wasla_auto
   flutter pub get
   ```
3. Tester sur le téléphone branché en USB (mode développeur activé) :
   ```
   flutter run
   ```
4. Fabriquer l'APK :
   ```
   flutter build apk --release
   ```
   Le fichier est dans `build/app/outputs/flutter-apk/app-release.apk`. Envoie-le sur le téléphone et installe-le (autoriser « sources inconnues »).

iPhone : il faut un Mac avec Xcode et un compte Apple Developer (`flutter build ios`).

## Structure

```
lib/
  main.dart                 démarrage, providers
  theme.dart                couleurs, polices, format DT
  data/models.dart          Vehicle, Part, Order, DeliveryJob…
  data/repository.dart      interface Repository + données fictives
  state/app_state.dart      panier, commande, suivi, état livreur
  screens/role_screen.dart  choix Client / Livreur
  screens/home_screen.dart  accueil client
  screens/parts_screen.dart pièces compatibles + panier
  screens/tracking_screen.dart suivi de commande
  screens/driver_screen.dart app livreur
```

## Ce qu'il reste à faire pour la vraie mise en production

1. **Backend** : base de données (catalogue, stocks, commandes, livreurs) + API. Écrire une classe `ApiRepository implements Repository` et la mettre à la place de `MockRepository` dans `main.dart`.
2. **Connexion** : numéro de téléphone + code SMS, rôle client/livreur/magasin.
3. **Carte et GPS** : `google_maps_flutter` + `geolocator`, position du livreur en temps réel.
4. **Notifications** : Firebase Cloud Messaging (nouvelle course, commande en route…).
5. **Espace magasin** : ajouter le catalogue, confirmer les commandes.
6. Remplacer les `[MARQUE]`, `[RÉF]`, `[TON ADRESSE]`, `[NOM DU LIVREUR]`, `[TARIF PAR COURSE]` et les numéros `+216 00 000 000`.
7. Publication : Google Play Console (compte unique) et App Store (abonnement annuel).
