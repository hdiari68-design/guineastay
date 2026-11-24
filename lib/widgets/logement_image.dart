import 'package:flutter/material.dart';

import '../theme.dart';

/// Affiche une image locale (assets/...) ou en ligne (https://...).
/// Si l'image ne charge pas, on affiche une icône de maison à la place.
class LogementImage extends StatelessWidget {
  final String source;
  final double? hauteur;
  final double? largeur;
  final BorderRadius rayon;

  const LogementImage({
    super.key,
    required this.source,
    this.hauteur,
    this.largeur,
    this.rayon = BorderRadius.zero,
  });

  @override
  Widget build(BuildContext context) {
    Widget remplacement() => Container(
          height: hauteur,
          width: largeur,
          color: Couleurs.grisClair,
          alignment: Alignment.center,
          child: const Icon(Icons.home_outlined,
              size: 40, color: Couleurs.texteSecondaire),
        );

    if (source.isEmpty) return ClipRRect(borderRadius: rayon, child: remplacement());

    final Widget image = source.startsWith('assets/')
        ? Image.asset(
            source,
            height: hauteur,
            width: largeur,
            fit: BoxFit.cover,
            errorBuilder: (context, erreur, pile) => remplacement(),
          )
        : Image.network(
            source,
            height: hauteur,
            width: largeur,
            fit: BoxFit.cover,
            errorBuilder: (context, erreur, pile) => remplacement(),
            loadingBuilder: (context, child, progression) =>
                progression == null ? child : remplacement(),
          );

    return ClipRRect(borderRadius: rayon, child: image);
  }
}
