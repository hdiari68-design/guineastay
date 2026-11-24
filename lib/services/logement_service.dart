import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../data/donnees_test.dart';
import '../models/logement.dart';

/// Lit et enregistre les logements dans Firestore (collection "logements").
class LogementService {
  LogementService._();

  static final _db = FirebaseFirestore.instance;
  static final _col = _db.collection('logements');

  /// Tous les logements affichés dans l'app : ceux publiés (Firestore)
  /// + les 6 logements de test (à retirer quand il y aura assez d'annonces).
  static final tous = ValueNotifier<List<Logement>>(List.of(logementsTest));

  static StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _abonnement;

  /// À appeler une fois au démarrage (dans main.dart).
  /// Met à jour [tous] en direct dès qu'une annonce est publiée.
  static void demarrer() {
    _abonnement ??= _col
        .orderBy('creeLe', descending: true)
        .snapshots()
        .listen(
      (snap) {
        final publies = snap.docs.map(Logement.fromFirestore).toList();
        tous.value = [...publies, ...logementsTest];
      },
      onError: (e) => debugPrint('Firestore (logements) : $e'),
    );
  }

  /// Enregistre une nouvelle annonce et marque son auteur comme hôte.
  static Future<void> publier(Logement logement) async {
    await _col.add({
      ...logement.toMap(),
      'creeLe': FieldValue.serverTimestamp(),
    });
    await _db
        .collection('utilisateurs')
        .doc(logement.hoteId)
        .set({'role': 'hote'}, SetOptions(merge: true));
  }
}
