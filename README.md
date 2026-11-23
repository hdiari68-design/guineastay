# GuineaStay — Your home in Guinea

Application Flutter (web, Android, iOS) de location de logements en Guinée.

## Lancer le projet

```bash
# 1. Créer un projet Flutter vide
flutter create guineastay --org com.guineastay --platforms=web,android,ios
cd guineastay

# 2. Remplacer par les fichiers de ce dossier :
#    - le dossier lib/ (tout)
#    - le dossier assets/ (logo)
#    - pubspec.yaml

# 3. Installer et lancer
flutter pub get
flutter run -d chrome      # version web (Phase 1)
```

## Organisation du code

```
lib/
├── main.dart                 point d'entrée
├── theme.dart                couleurs du logo + style des champs/boutons
├── models/
│   ├── logement.dart         un logement (titre, ville, prix, équipements...)
│   └── reservation.dart      dates, voyageurs, calcul du prix (+ 4 % de frais)
├── data/
│   ├── donnees_test.dart     6 logements de test (en attendant le backend)
│   └── app_state.dart        onglet actif, favoris, réservations
├── utils/format.dart         dates et prix
├── widgets/                  morceaux réutilisables (image, cartes, prix...)
└── screens/                  les écrans de la maquette Figma
    ├── shell.dart            barre du bas : Accueil / Recherche / Favoris / Réservations / Profil
    ├── accueil_screen.dart
    ├── recherche_screen.dart
    ├── resultats_screen.dart
    ├── details_screen.dart
    ├── reservation_screen.dart
    ├── paiement_screen.dart  Visa, Orange Money, MTN, sur place (SIMULÉ)
    ├── confirmation_screen.dart
    └── autres_onglets.dart   Favoris, Mes réservations, Profil
```

## Ce qui marche déjà (étape 1)

Parcours complet de la maquette : accueil → recherche avec filtres → résultats →
détails (favori ♥) → réservation (dates + voyageurs + prix) → paiement (formulaire
validé) → confirmation → « Mes réservations ».

Les données sont **en mémoire** : elles disparaissent quand on relance l'app.

## Prochaines étapes (pour remplir la Phase 1 de la proposition)

1. **Backend** : Firebase (Authentication + Firestore + Storage pour les photos).
2. **Inscription / connexion** : écrans à dessiner dans Figma puis à coder.
3. **Publication d'annonces** (côté hôte) : écran « Publier un logement » à dessiner
   dans Figma (photos, prix, équipements...).
4. Remplacer `donnees_test.dart` par la lecture des annonces dans Firestore.
5. Phase 2 : vrai paiement via un prestataire (Orange Money, MTN, Visa).
