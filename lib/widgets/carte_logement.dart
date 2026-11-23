import 'package:flutter/material.dart';

import '../models/logement.dart';
import '../screens/details_screen.dart';
import '../theme.dart';
import '../utils/format.dart';
import 'logement_image.dart';

/// Carte verticale utilisée dans la grille de l'accueil.
class CarteLogement extends StatelessWidget {
  final Logement logement;

  const CarteLogement({super.key, required this.logement});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DetailsScreen(logement: logement)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: LogementImage(
              source: logement.imageUrl,
              largeur: double.infinity,
              rayon: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(height: 6),
          Text(logement.titre,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(logement.lieu,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Couleurs.texteSecondaire, fontSize: 12)),
          Text('${formaterPrix(logement.prixNuit)} / nuit',
              style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
