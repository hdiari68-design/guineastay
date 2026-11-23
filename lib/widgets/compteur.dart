import 'package:flutter/material.dart';

import '../theme.dart';

/// Petit compteur  (–)  (+)  pour le nombre de voyageurs.
class Compteur extends StatelessWidget {
  final int valeur;
  final ValueChanged<int> onChange;
  final int min;
  final int max;

  const Compteur({
    super.key,
    required this.valeur,
    required this.onChange,
    this.min = 1,
    this.max = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          visualDensity: VisualDensity.compact,
          onPressed: valeur > min ? () => onChange(valeur - 1) : null,
          icon: const Icon(Icons.remove_circle_outline, color: Couleurs.bleu),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          onPressed: valeur < max ? () => onChange(valeur + 1) : null,
          icon: const Icon(Icons.add_circle_outline, color: Couleurs.bleu),
        ),
      ],
    );
  }
}
