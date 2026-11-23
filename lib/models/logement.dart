class Logement {
  final String id;
  final String titre;
  final String ville;
  final String quartier;
  final String type; // 'Maison', 'Appartement' ou 'Chambre'
  final String description;
  final String imageUrl;
  final double prixNuit;
  final int chambres;
  final int voyageursMax;
  final double note;
  final List<String> equipements; // 'Piscine', 'Climatisation', 'Wi-Fi', ...

  const Logement({
    required this.id,
    required this.titre,
    required this.ville,
    required this.quartier,
    required this.type,
    required this.description,
    required this.imageUrl,
    required this.prixNuit,
    required this.chambres,
    required this.voyageursMax,
    required this.note,
    required this.equipements,
  });

  String get lieu => '$quartier, $ville';
}
