import 'package:flutter/material.dart';

import '../models/reservation.dart';
import '../theme.dart';
import '../utils/format.dart';
import 'logement_image.dart';

/// En-tête : petite image + nom du logement + lieu.
class EnteteLogement extends StatelessWidget {
  final Reservation reservation;

  const EnteteLogement({super.key, required this.reservation});

  @override
  Widget build(BuildContext context) {
    final l = reservation.logement;
    return Row(
      children: [
        LogementImage(
          source: l.imageUrl,
          largeur: 110,
          hauteur: 80,
          rayon: BorderRadius.circular(12),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.titre, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text(l.lieu, style: const TextStyle(color: Couleurs.texteSecondaire)),
            ],
          ),
        ),
      ],
    );
  }
}

/// Case grise "Date d'arrivée    12 déc. 2026" (cliquable si onTap est donné).
class ChampInfo extends StatelessWidget {
  final String libelle;
  final String valeur;
  final VoidCallback? onTap;
  final Widget? fin;

  const ChampInfo({super.key, required this.libelle, required this.valeur, this.onTap, this.fin});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Couleurs.grisClair,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Text(libelle),
                const Spacer(),
                Text(valeur, style: const TextStyle(fontWeight: FontWeight.w600)),
                if (fin != null) ...[const SizedBox(width: 8), fin!],
                if (onTap != null && fin == null) ...[
                  const SizedBox(width: 8),
                  const Icon(Icons.edit_calendar, size: 18, color: Couleurs.bleu),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bloc "Détail du prix" : 150 $ × 5 nuits, frais de service, total.
class DetailPrix extends StatelessWidget {
  final Reservation reservation;

  const DetailPrix({super.key, required this.reservation});

  @override
  Widget build(BuildContext context) {
    final r = reservation;
    Widget ligne(String gauche, String droite, {bool gras = false}) {
      final style = TextStyle(
        fontWeight: gras ? FontWeight.bold : FontWeight.normal,
        fontSize: gras ? 16 : 14,
      );
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Text(gauche, style: style),
          const Spacer(),
          Text(droite, style: style),
        ]),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Détail du prix',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        ligne('${formaterPrix(r.logement.prixNuit)} × ${r.nuits} nuit${r.nuits > 1 ? 's' : ''}',
            formaterPrix(r.sousTotal)),
        ligne('Frais de service', formaterPrix(r.fraisService)),
        const Divider(),
        ligne('Total', formaterPrix(r.total), gras: true),
      ],
    );
  }
}
