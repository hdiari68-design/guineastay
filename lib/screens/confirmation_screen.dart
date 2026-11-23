import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../models/reservation.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/infos_reservation.dart';

/// Écran CONFIRMATION : "Réservation confirmée !"
class ConfirmationScreen extends StatelessWidget {
  final Reservation reservation;

  const ConfirmationScreen({super.key, required this.reservation});

  /// Revient à la première page (le Shell) puis ouvre l'onglet voulu.
  void _allerA(BuildContext context, int onglet) {
    Navigator.popUntil(context, (route) => route.isFirst);
    ongletActif.value = onglet;
  }

  @override
  Widget build(BuildContext context) {
    final r = reservation;
    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Icon(Icons.check_circle, color: Couleurs.vert, size: 90),
          const SizedBox(height: 8),
          const Text('Réservation confirmée !',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          EnteteLogement(reservation: r),
          const SizedBox(height: 16),
          ChampInfo(libelle: "Date d'arrivée", valeur: formaterDate(r.arrivee)),
          ChampInfo(libelle: 'Date de départ', valeur: formaterDate(r.depart)),
          ChampInfo(libelle: 'Nombre de voyageurs', valeur: '${r.voyageurs}'),
          ChampInfo(libelle: 'Paiement', valeur: r.moyenPaiement),
          const SizedBox(height: 8),
          DetailPrix(reservation: r),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => _allerA(context, 3),
            child: const Text('Voir mes réservations'),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () => _allerA(context, 0),
            child: const Text("Retour à l'accueil"),
          ),
        ],
      ),
    );
  }
}
