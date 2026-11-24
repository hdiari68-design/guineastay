import 'package:cloud_firestore/cloud_firestore.dart';

class Logement {
  final String id;
  final String titre;
  final String ville;
  final String quartier;
  final String type; // 'Maison', 'Appartement' ou 'Chambre'
  final String description;
  final String imageUrl; // photo principale
  final List<String> photos; // toutes les photos (Cloudinary)
  final double prixNuit;
  final int chambres;
  final int voyageursMax;
  final double note; // 0 = pas encore noté
  final List<String> equipements; // 'Piscine', 'Climatisation', 'Wi-Fi', ...
  final String hoteId; // uid Firebase de la personne qui a publié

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
    this.photos = const [],
    this.hoteId = '',
  });

  String get lieu => '$quartier, $ville';

  /// "4.8" ou "Nouveau" si le logement n'a pas encore de note.
  String get noteTexte => note > 0 ? note.toStringAsFixed(1) : 'Nouveau';

  /// Pour enregistrer dans Firestore.
  Map<String, dynamic> toMap() => {
        'titre': titre,
        'ville': ville,
        'quartier': quartier,
        'type': type,
        'description': description,
        'imageUrl': imageUrl,
        'photos': photos,
        'prixNuit': prixNuit,
        'chambres': chambres,
        'voyageursMax': voyageursMax,
        'note': note,
        'equipements': equipements,
        'hoteId': hoteId,
      };

  /// Pour relire un logement depuis Firestore.
  factory Logement.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    final photos = List<String>.from(d['photos'] ?? const <String>[]);
    return Logement(
      id: doc.id,
      titre: d['titre'] ?? '',
      ville: d['ville'] ?? '',
      quartier: d['quartier'] ?? '',
      type: d['type'] ?? 'Maison',
      description: d['description'] ?? '',
      imageUrl: d['imageUrl'] ?? (photos.isNotEmpty ? photos.first : ''),
      photos: photos,
      prixNuit: (d['prixNuit'] as num? ?? 0).toDouble(),
      chambres: (d['chambres'] as num? ?? 1).toInt(),
      voyageursMax: (d['voyageursMax'] as num? ?? 1).toInt(),
      note: (d['note'] as num? ?? 0).toDouble(),
      equipements: List<String>.from(d['equipements'] ?? const <String>[]),
      hoteId: d['hoteId'] ?? '',
    );
  }
}
