import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/reservation.dart';

/// Enregistre et lit les réservations dans Firestore (collection "reservations").
class ReservationService {
  ReservationService._();

  static final _col = FirebaseFirestore.instance.collection('reservations');

  /// Enregistre la réservation et renvoie sa version avec l'identifiant Firestore.
  static Future<Reservation> creer(Reservation r) async {
    final doc = await _col.add({
      ...r.toMap(),
      'creeLe': FieldValue.serverTimestamp(),
    });
    return r.copier(id: doc.id);
  }

  /// Les réservations faites PAR le voyageur [uid] (onglet "Réservations").
  static Stream<List<Reservation>> duVoyageur(String uid) =>
      _ecouter(_col.where('voyageurId', isEqualTo: uid));

  /// Les réservations reçues POUR les logements de l'hôte [uid].
  static Stream<List<Reservation>> deLHote(String uid) =>
      _ecouter(_col.where('hoteId', isEqualTo: uid));

  /// Le voyageur annule : on garde la trace, on change seulement le statut.
  static Future<void> annuler(String id) =>
      _col.doc(id).update({'statut': 'annulee'});

  /// Tri dans l'app (séjour le plus proche en premier) pour éviter
  /// d'avoir à créer un index Firestore.
  static Stream<List<Reservation>> _ecouter(Query<Map<String, dynamic>> requete) =>
      requete.snapshots().map((snap) {
        final liste = snap.docs.map(Reservation.fromFirestore).toList();
        liste.sort((a, b) => b.arrivee.compareTo(a.arrivee));
        return liste;
      });
}
