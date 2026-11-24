import 'package:flutter/material.dart';

import '../models/conversation.dart';
import '../services/auth_service.dart';
import '../services/message_service.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/logement_image.dart';
import 'chat_screen.dart';

/// Écran MESSAGES : toutes mes conversations (voyageur ET hôte).
class ConversationsScreen extends StatelessWidget {
  const ConversationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final moi = AuthService.actuel!.uid;

    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: StreamBuilder<List<Conversation>>(
        stream: MessageService.mesConversations(moi),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Erreur : ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final liste = snapshot.data!;
          if (liste.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Aucun message pour le moment.\n'
                  'Ouvre un logement et touche « Contacter l\'hôte ».',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Couleurs.texteSecondaire),
                ),
              ),
            );
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: ListView.separated(
                itemCount: liste.length,
                separatorBuilder: (_, __) => const Divider(height: 1, indent: 84),
                itemBuilder: (context, i) {
                  final c = liste[i];
                  final nonLu = c.nonLuPour(moi);
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    leading: LogementImage(
                      source: c.logementImage,
                      largeur: 56,
                      hauteur: 56,
                      rayon: BorderRadius.circular(28),
                    ),
                    title: Text(
                      c.titrePour(moi),
                      style: TextStyle(fontWeight: nonLu ? FontWeight.bold : FontWeight.w500),
                    ),
                    subtitle: Text(
                      c.dernierMessage,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: nonLu ? Colors.black : Couleurs.texteSecondaire,
                        fontWeight: nonLu ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (c.majLe != null)
                          Text(formaterMoment(c.majLe!),
                              style: const TextStyle(
                                  fontSize: 12, color: Couleurs.texteSecondaire)),
                        if (nonLu) ...[
                          const SizedBox(height: 4),
                          const CircleAvatar(radius: 5, backgroundColor: Couleurs.bleu),
                        ],
                      ],
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ChatScreen(conversation: c)),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
