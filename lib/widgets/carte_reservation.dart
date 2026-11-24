import 'package:flutter/material.dart';

import '../models/conversation.dart';
import '../models/reservation.dart';
import '../screens/chat_screen.dart';
import '../services/reservation_service.dart';
import '../theme.dart';
import '../utils/format.dart';
import 'bouton_contacter.dart';
import 'logement_image.dart';

/// Une réservation dans une liste.
/// [pourHote] = true : on affiche le nom du voyageur (écran "Réservations reçues").
class CarteReservation extends StatelessWidget {
  final Reservation reservation;
  final bool pourHote;

  const CarteReservation({super.key, required this.reservation, this.pourHote = false});

  Future<void> _annuler(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Annuler la réservation ?'),
        content: Text('Ton séjour à « ${reservation.logement.titre} » sera annulé.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false), child: const Text('Non')),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Colors.red, minimumSize: const Size(100, 40)),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Oui, annuler'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ReservationService.annuler(reservation);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Annulation impossible : $e')));
      }
    }
  }

  void _contacter(BuildContext context) {
    final r = reservation;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          conversation: Conversation.nouvelle(
            logement: r.logement,
            voyageurId: r.voyageurId,
            voyageurNom: r.voyageurNom,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = reservation;
    final (texteStatut, couleurStatut) = r.estAnnulee
        ? ('Annulée', Colors.red)
        : r.estPassee
            ? ('Terminée', Couleurs.texteSecondaire)
            : ('Confirmée', Couleurs.vert);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LogementImage(
                  source: r.logement.imageUrl,
                  largeur: 80,
                  hauteur: 80,
                  rayon: BorderRadius.circular(8),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.logement.titre,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(r.logement.lieu,
                          style: const TextStyle(color: Couleurs.texteSecondaire)),
                      const SizedBox(height: 4),
                      Text('${formaterPlage(r.arrivee, r.depart)} · '
                          '${r.nuits} nuit${r.nuits > 1 ? 's' : ''} · '
                          '${r.voyageurs} voyageur${r.voyageurs > 1 ? 's' : ''}'),
                      if (pourHote && r.voyageurNom.isNotEmpty)
                        Text('Voyageur : ${r.voyageurNom}'),
                      Text(r.moyenPaiement,
                          style: const TextStyle(color: Couleurs.texteSecondaire, fontSize: 13)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(formaterPrix(r.total),
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: couleurStatut.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(texteStatut,
                          style: TextStyle(color: couleurStatut, fontSize: 12)),
                    ),
                  ],
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (peutContacter(r.logement))
                  TextButton.icon(
                    onPressed: () => _contacter(context),
                    icon: const Icon(Icons.chat_bubble_outline, size: 18),
                    label: Text(pourHote ? 'Écrire au voyageur' : 'Écrire à l\'hôte'),
                  ),
                // Le voyageur peut annuler tant que le séjour n'a pas commencé.
                if (!pourHote && !r.estAnnulee && r.arrivee.isAfter(DateTime.now()))
                  TextButton(
                    onPressed: () => _annuler(context),
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                    child: const Text('Annuler'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
