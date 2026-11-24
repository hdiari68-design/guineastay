import 'package:flutter/material.dart';

import '../models/logement.dart';
import '../screens/details_screen.dart';
import '../theme.dart';
import '../utils/format.dart';
import 'logement_image.dart';

/// Ligne horizontale (image à gauche, infos à droite) : écran "Résultat de recherche".
class LigneLogement extends StatelessWidget {
  final Logement logement;
  final DateTime? arrivee;
  final DateTime? depart;
  final int voyageurs;

  const LigneLogement({
    super.key,
    required this.logement,
    this.arrivee,
    this.depart,
    this.voyageurs = 1,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DetailsScreen(
            logement: logement,
            arrivee: arrivee,
            depart: depart,
            voyageurs: voyageurs,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LogementImage(
              source: logement.imageUrl,
              largeur: 140,
              hauteur: 100,
              rayon: BorderRadius.circular(10),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(logement.titre,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(logement.lieu,
                      style: const TextStyle(color: Couleurs.texteSecondaire)),
                  const SizedBox(height: 4),
                  Text('${formaterPrix(logement.prixNuit)} / nuit',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text('${logement.chambres} chambre${logement.chambres > 1 ? 's' : ''}'),
                  Row(children: [
                    const Icon(Icons.star, size: 16, color: Colors.amber),
                    Text(' ${logement.noteTexte}'),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
