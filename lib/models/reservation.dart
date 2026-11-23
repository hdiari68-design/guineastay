import 'logement.dart';

class Reservation {
  /// Frais de service de la plateforme (4 %, soit 30 $ sur 750 $ comme dans la maquette).
  static const tauxFrais = 0.04;

  final Logement logement;
  final DateTime arrivee;
  final DateTime depart;
  final int voyageurs;
  final String moyenPaiement;

  const Reservation({
    required this.logement,
    required this.arrivee,
    required this.depart,
    required this.voyageurs,
    this.moyenPaiement = '',
  });

  int get nuits => depart.difference(arrivee).inDays;
  double get sousTotal => logement.prixNuit * nuits;
  double get fraisService => (sousTotal * tauxFrais).roundToDouble();
  double get total => sousTotal + fraisService;

  Reservation avecPaiement(String moyen) => Reservation(
        logement: logement,
        arrivee: arrivee,
        depart: depart,
        voyageurs: voyageurs,
        moyenPaiement: moyen,
      );
}
