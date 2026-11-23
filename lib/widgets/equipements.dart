import 'package:flutter/material.dart';

import '../theme.dart';

IconData iconeEquipement(String nom) {
  switch (nom) {
    case 'Piscine':
      return Icons.pool;
    case 'Climatisation':
      return Icons.ac_unit;
    case 'Wi-Fi':
      return Icons.wifi;
    case 'Parking':
      return Icons.local_parking;
    case 'Groupe électrogène':
      return Icons.bolt;
    default:
      return Icons.check_circle_outline;
  }
}

/// Rangée d'icônes : Piscine, 2 chambres, Climatisation, Wi-Fi...
class LigneEquipements extends StatelessWidget {
  final List<String> equipements;
  final int chambres;

  const LigneEquipements({super.key, required this.equipements, required this.chambres});

  @override
  Widget build(BuildContext context) {
    final elements = <MapEntry<IconData, String>>[
      MapEntry(Icons.bed_outlined, '$chambres chambre${chambres > 1 ? 's' : ''}'),
      for (final e in equipements) MapEntry(iconeEquipement(e), e),
    ];

    return Wrap(
      spacing: 20,
      runSpacing: 12,
      children: [
        for (final el in elements)
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(el.key, color: Couleurs.bleu),
              const SizedBox(height: 4),
              Text(el.value, style: const TextStyle(fontSize: 12)),
            ],
          ),
      ],
    );
  }
}
