import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../data/donnees_test.dart';
import '../models/logement.dart';
import 'reservation_service.dart';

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

  /// Les annonces publiées par l'hôte [uid] (écran "Mes annonces").
  static Stream<List<Logement>> deLHote(String uid) =>
      _col.where('hoteId', isEqualTo: uid).snapshots().map(
            (snap) => snap.docs.map(Logement.fromFirestore).toList(),
          );

  /// Met à jour une annonce existante (la note n'est jamais modifiée ici).
  static Future<void> modifier(Logement logement) {
    final donnees = logement.toMap()..remove('note');
    return _col.doc(logement.id).update({
      ...donnees,
      'modifieLe': FieldValue.serverTimestamp(),
    });
  }

  /// Supprime une annonce, SAUF si un voyageur a une réservation à venir.
  static Future<void> supprimer(Logement logement) async {
    final reservations = await ReservationService.deLHote(logement.hoteId).first;
    final aVenir = reservations.any((r) =>
        r.logement.id == logement.id && !r.estAnnulee && r.depart.isAfter(DateTime.now()));
    if (aVenir) {
      throw Exception(
          'Ce logement a des réservations à venir. Attends la fin des séjours avant de le supprimer.');
    }
    await _col.doc(logement.id).delete();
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
