import 'package:cloud_firestore/cloud_firestore.dart';

import 'logement.dart';

class Reservation {
  /// Frais de service de la plateforme (4 %, soit 30 $ sur 750 $ comme dans la maquette).
  static const tauxFrais = 0.04;

  final String id; // vide tant que la réservation n'est pas enregistrée
  final Logement logement;
  final DateTime arrivee;
  final DateTime depart;
  final int voyageurs;
  final String moyenPaiement;
  final String statut; // 'confirmee' ou 'annulee'
  final String voyageurId;
  final String voyageurNom;

  const Reservation({
    required this.logement,
    required this.arrivee,
    required this.depart,
    required this.voyageurs,
    this.id = '',
    this.moyenPaiement = '',
    this.statut = 'confirmee',
    this.voyageurId = '',
    this.voyageurNom = '',
  });

  int get nuits => depart.difference(arrivee).inDays;
  double get sousTotal => logement.prixNuit * nuits;
  double get fraisService => (sousTotal * tauxFrais).roundToDouble();
  double get total => sousTotal + fraisService;

  bool get estAnnulee => statut == 'annulee';

  /// Le séjour est-il terminé ?
  bool get estPassee => depart.isBefore(DateTime.now());

  Reservation copier({
    String? id,
    String? moyenPaiement,
    String? voyageurId,
    String? voyageurNom,
  }) =>
      Reservation(
        id: id ?? this.id,
        logement: logement,
        arrivee: arrivee,
        depart: depart,
        voyageurs: voyageurs,
        moyenPaiement: moyenPaiement ?? this.moyenPaiement,
        statut: statut,
        voyageurId: voyageurId ?? this.voyageurId,
        voyageurNom: voyageurNom ?? this.voyageurNom,
      );

  /// Pour enregistrer dans Firestore. On garde une copie des infos du
  /// logement (titre, photo, prix...) : si l'hôte change son prix plus tard,
  /// la réservation garde le prix payé.
  Map<String, dynamic> toMap() => {
        'logementId': logement.id,
        'logementTitre': logement.titre,
        'logementImage': logement.imageUrl,
        'ville': logement.ville,
        'quartier': logement.quartier,
        'prixNuit': logement.prixNuit,
        'hoteId': logement.hoteId,
        'voyageurId': voyageurId,
        'voyageurNom': voyageurNom,
        'arrivee': Timestamp.fromDate(arrivee),
        'depart': Timestamp.fromDate(depart),
        'voyageurs': voyageurs,
        'nuits': nuits,
        'total': total,
        'moyenPaiement': moyenPaiement,
        'statut': statut,
      };

  factory Reservation.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return Reservation(
      id: doc.id,
      logement: Logement(
        id: d['logementId'] ?? '',
        titre: d['logementTitre'] ?? '',
        ville: d['ville'] ?? '',
        quartier: d['quartier'] ?? '',
        type: '',
        description: '',
        imageUrl: d['logementImage'] ?? '',
        prixNuit: (d['prixNuit'] as num? ?? 0).toDouble(),
        chambres: 1,
        voyageursMax: 1,
        note: 0,
        equipements: const [],
        hoteId: d['hoteId'] ?? '',
      ),
      arrivee: (d['arrivee'] as Timestamp).toDate(),
      depart: (d['depart'] as Timestamp).toDate(),
      voyageurs: (d['voyageurs'] as num? ?? 1).toInt(),
      moyenPaiement: d['moyenPaiement'] ?? '',
      statut: d['statut'] ?? 'confirmee',
      voyageurId: d['voyageurId'] ?? '',
      voyageurNom: d['voyageurNom'] ?? '',
    );
  }
}
