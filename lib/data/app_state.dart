import 'package:flutter/foundation.dart';

import '../models/reservation.dart';

/// État global simple (sans package) : chaque écran "écoute" ces valeurs
/// avec un ValueListenableBuilder. Plus tard on pourra passer à Provider/Riverpod.

/// Onglet sélectionné dans la barre du bas (0 = Accueil ... 4 = Profil).
final ongletActif = ValueNotifier<int>(0);

/// Réservations confirmées par l'utilisateur.
final mesReservations = ValueNotifier<List<Reservation>>([]);

/// Identifiants des logements mis en favoris.
final favoris = ValueNotifier<Set<String>>({});

void ajouterReservation(Reservation r) {
  mesReservations.value = [...mesReservations.value, r];
}

void basculerFavori(String id) {
  final nouveau = {...favoris.value};
  if (!nouveau.remove(id)) nouveau.add(id);
  favoris.value = nouveau;
}
