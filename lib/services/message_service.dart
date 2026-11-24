import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/conversation.dart';

/// Messagerie : "conversations/{id}" + "conversations/{id}/messages/{msg}".
class MessageService {
  MessageService._();

  static final _db = FirebaseFirestore.instance;
  static final _col = _db.collection('conversations');

  /// Toutes les conversations où [uid] participe (la plus récente en haut).
  static Stream<List<Conversation>> mesConversations(String uid) =>
      _col.where('participants', arrayContains: uid).snapshots().map((snap) {
        final liste = snap.docs.map(Conversation.fromFirestore).toList();
        liste.sort((a, b) =>
            (b.majLe ?? DateTime.now()).compareTo(a.majLe ?? DateTime.now()));
        return liste;
      });

  /// Les messages d'une conversation, du plus ancien au plus récent.
  static Stream<List<Message>> messages(String conversationId) => _col
      .doc(conversationId)
      .collection('messages')
      .orderBy('envoyeLe')
      .snapshots()
      .map((snap) => snap.docs.map(Message.fromFirestore).toList());

  /// Envoie un message. Crée la conversation au 1er message.
  static Future<void> envoyer(Conversation c, String expediteurId, String texte) async {
    final convRef = _col.doc(c.id);
    final lot = _db.batch()
      ..set(
        convRef,
        {
          'participants': [c.voyageurId, c.hoteId],
          'voyageurId': c.voyageurId,
          'voyageurNom': c.voyageurNom,
          'hoteId': c.hoteId,
          'logementId': c.logementId,
          'logementTitre': c.logementTitre,
          'logementImage': c.logementImage,
          'dernierMessage': texte,
          'majLe': FieldValue.serverTimestamp(),
          // L'expéditeur a lu, l'autre personne a un message non lu.
          'luParVoyageur': expediteurId == c.voyageurId,
          'luParHote': expediteurId == c.hoteId,
        },
        SetOptions(merge: true),
      )
      ..set(convRef.collection('messages').doc(), {
        'expediteurId': expediteurId,
        'texte': texte,
        'envoyeLe': FieldValue.serverTimestamp(),
      });
    await lot.commit();
  }

  /// Marque la conversation comme lue pour [uid] (si elle existe déjà).
  static Future<void> marquerLu(Conversation c, String uid) async {
    try {
      await _col.doc(c.id).update({
        c.estVoyageur(uid) ? 'luParVoyageur' : 'luParHote': true,
      });
    } catch (_) {
      // Conversation pas encore créée : rien à marquer.
    }
  }
}
