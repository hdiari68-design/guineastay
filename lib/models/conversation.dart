import 'package:cloud_firestore/cloud_firestore.dart';

import 'logement.dart';

/// Une discussion entre UN voyageur et l'hôte d'UN logement.
/// Identifiant fixe "logementId_voyageurId" : un voyageur a une seule
/// conversation par logement, même s'il écrit plusieurs fois.
class Conversation {
  final String id;
  final String logementId;
  final String logementTitre;
  final String logementImage;
  final String voyageurId;
  final String voyageurNom;
  final String hoteId;
  final String dernierMessage;
  final DateTime? majLe;
  final bool luParVoyageur;
  final bool luParHote;

  const Conversation({
    required this.id,
    required this.logementId,
    required this.logementTitre,
    required this.logementImage,
    required this.voyageurId,
    required this.voyageurNom,
    required this.hoteId,
    this.dernierMessage = '',
    this.majLe,
    this.luParVoyageur = true,
    this.luParHote = true,
  });

  static String idPour(String logementId, String voyageurId) => '${logementId}_$voyageurId';

  /// Conversation pas encore enregistrée (elle le sera au 1er message).
  factory Conversation.nouvelle({
    required Logement logement,
    required String voyageurId,
    required String voyageurNom,
  }) =>
      Conversation(
        id: idPour(logement.id, voyageurId),
        logementId: logement.id,
        logementTitre: logement.titre,
        logementImage: logement.imageUrl,
        voyageurId: voyageurId,
        voyageurNom: voyageurNom,
        hoteId: logement.hoteId,
      );

  bool estVoyageur(String uid) => uid == voyageurId;

  bool nonLuPour(String uid) => estVoyageur(uid) ? !luParVoyageur : !luParHote;

  /// Le voyageur voit le nom du logement, l'hôte voit qui lui écrit.
  String titrePour(String uid) => estVoyageur(uid)
      ? logementTitre
      : (voyageurNom.isEmpty ? 'Voyageur' : voyageurNom);

  String sousTitrePour(String uid) => estVoyageur(uid) ? 'Hôte' : logementTitre;

  factory Conversation.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return Conversation(
      id: doc.id,
      logementId: d['logementId'] ?? '',
      logementTitre: d['logementTitre'] ?? '',
      logementImage: d['logementImage'] ?? '',
      voyageurId: d['voyageurId'] ?? '',
      voyageurNom: d['voyageurNom'] ?? '',
      hoteId: d['hoteId'] ?? '',
      dernierMessage: d['dernierMessage'] ?? '',
      majLe: (d['majLe'] as Timestamp?)?.toDate(),
      luParVoyageur: d['luParVoyageur'] ?? true,
      luParHote: d['luParHote'] ?? true,
    );
  }
}

class Message {
  final String id;
  final String expediteurId;
  final String texte;
  final DateTime envoyeLe;

  const Message({
    required this.id,
    required this.expediteurId,
    required this.texte,
    required this.envoyeLe,
  });

  factory Message.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return Message(
      id: doc.id,
      expediteurId: d['expediteurId'] ?? '',
      texte: d['texte'] ?? '',
      // Juste après l'envoi, l'heure du serveur n'est pas encore connue.
      envoyeLe: (d['envoyeLe'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
