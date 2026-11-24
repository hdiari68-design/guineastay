import 'package:flutter/material.dart';

import '../models/reservation.dart';
import '../services/auth_service.dart';
import '../services/reservation_service.dart';
import '../theme.dart';
import '../widgets/carte_reservation.dart';

/// Écran HÔTE : les réservations reçues pour ses logements.
class ReservationsRecuesScreen extends StatelessWidget {
  const ReservationsRecuesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = AuthService.actuel!.uid;

    return Scaffold(
      appBar: AppBar(title: const Text('Réservations reçues')),
      body: StreamBuilder<List<Reservation>>(
        stream: ReservationService.deLHote(uid),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Erreur : ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final liste = snapshot.data!;
          if (liste.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Aucune réservation reçue pour le moment.\n'
                  'Elles apparaîtront ici dès qu\'un voyageur réservera un de tes logements.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Couleurs.texteSecondaire),
                ),
              ),
            );
          }

          final actives = liste.where((r) => !r.estAnnulee).toList();
          final revenus = actives.fold<double>(0, (s, r) => s + r.sousTotal);

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    color: Couleurs.bleu,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _chiffre('${actives.length}', 'réservations'),
                          _chiffre('\$${revenus.toStringAsFixed(0)}', 'revenus (hors frais)'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final r in liste) CarteReservation(reservation: r, pourHote: true),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _chiffre(String valeur, String libelle) => Column(
        children: [
          Text(valeur,
              style: const TextStyle(
                  color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          Text(libelle, style: const TextStyle(color: Colors.white70)),
        ],
      );
}
