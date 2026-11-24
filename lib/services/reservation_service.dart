import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/reservation.dart';

/// Erreur lancée quand les dates choisies sont déjà réservées.
class DatesIndisponibles implements Exception {
  @override
  String toString() =>
      'Ces dates sont déjà réservées pour ce logement. Choisis d\'autres dates.';
}

/// Enregistre et lit les réservations dans Firestore.
///
/// Deux endroits :
/// - "reservations" : la réservation complète (privée : voyageur + hôte)
/// - "logements/{id}/occupations" : seulement les dates (publique), pour que
///   tout le monde sache quelles dates sont prises, sans voir qui a réservé.
class ReservationService {
  ReservationService._();

  static final _db = FirebaseFirestore.instance;
  static final _col = _db.collection('reservations');

  static CollectionReference<Map<String, dynamic>> _occupations(String logementId) =>
      _db.collection('logements').doc(logementId).collection('occupations');

  /// Les périodes déjà réservées d'un logement (départ exclu).
  static Future<List<DateTimeRange>> periodesOccupees(String logementId) async {
    final snap = await _occupations(logementId).get();
    return snap.docs
        .map((d) => DateTimeRange(
              start: (d['arrivee'] as Timestamp).toDate(),
              end: (d['depart'] as Timestamp).toDate(),
            ))
        .toList();
  }

  /// Deux séjours se chevauchent si l'un commence avant que l'autre finisse.
  /// Le jour du départ est libre : quelqu'un peut arriver le jour où l'autre part.
  static bool chevauche(DateTimeRange a, DateTime arrivee, DateTime depart) =>
      arrivee.isBefore(a.end) && a.start.isBefore(depart);

  /// Vérifie les dates puis enregistre la réservation ET son occupation
  /// en une seule opération (les deux, ou aucune).
  static Future<Reservation> creer(Reservation r) async {
    final occupees = await periodesOccupees(r.logement.id);
    if (occupees.any((p) => chevauche(p, r.arrivee, r.depart))) {
      throw DatesIndisponibles();
    }

    final doc = _col.doc(); // Firestore choisit l'identifiant
    final lot = _db.batch()
      ..set(doc, {
        ...r.toMap(),
        'creeLe': FieldValue.serverTimestamp(),
      })
      ..set(_occupations(r.logement.id).doc(doc.id), {
        'arrivee': Timestamp.fromDate(r.arrivee),
        'depart': Timestamp.fromDate(r.depart),
      });
    await lot.commit();
    return r.copier(id: doc.id);
  }

  /// Les réservations faites PAR le voyageur [uid] (onglet "Réservations").
  static Stream<List<Reservation>> duVoyageur(String uid) =>
      _ecouter(_col.where('voyageurId', isEqualTo: uid));

  /// Les réservations reçues POUR les logements de l'hôte [uid].
  static Stream<List<Reservation>> deLHote(String uid) =>
      _ecouter(_col.where('hoteId', isEqualTo: uid));

  /// Le voyageur annule : le statut change et les dates redeviennent libres.
  static Future<void> annuler(Reservation r) async {
    final lot = _db.batch()
      ..update(_col.doc(r.id), {'statut': 'annulee'})
      ..delete(_occupations(r.logement.id).doc(r.id));
    await lot.commit();
  }

  /// Tri dans l'app (séjour le plus récent en premier) pour éviter
  /// d'avoir à créer un index Firestore.
  static Stream<List<Reservation>> _ecouter(Query<Map<String, dynamic>> requete) =>
      requete.snapshots().map((snap) {
        final liste = snap.docs.map(Reservation.fromFirestore).toList();
        liste.sort((a, b) => b.arrivee.compareTo(a.arrivee));
        return liste;
      });
}
