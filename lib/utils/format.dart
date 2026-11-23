const _mois = [
  'janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin',
  'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.',
];

/// 12 déc. 2026
String formaterDate(DateTime d) => '${d.day} ${_mois[d.month - 1]} ${d.year}';

/// 12-20 déc.
String formaterPlage(DateTime debut, DateTime fin) =>
    debut.month == fin.month
        ? '${debut.day}-${fin.day} ${_mois[fin.month - 1]}'
        : '${debut.day} ${_mois[debut.month - 1]} - ${fin.day} ${_mois[fin.month - 1]}';

/// Pour l'instant en dollars comme dans la maquette Figma.
/// Pour passer au franc guinéen, il suffit de changer cette fonction.
String formaterPrix(double montant) => '\$${montant.toStringAsFixed(0)}';
