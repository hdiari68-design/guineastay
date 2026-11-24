import 'package:flutter/material.dart';

import '../models/conversation.dart';
import '../models/logement.dart';
import '../screens/chat_screen.dart';
import '../screens/connexion_screen.dart';
import '../services/auth_service.dart';

/// Ouvre la discussion avec l'hôte de [logement] (connexion demandée si besoin).

Future<void> contacterHote(BuildContext context, Logement logement) async {
  if (AuthService.actuel == null) {
    final connecte = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const ConnexionScreen()),
    );
    if (connecte != true || !context.mounted) return;
  }
  final moi = AuthService.actuel!;
  if (logement.hoteId == moi.uid) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('C\'est ton propre logement 🙂')),
    );
    return;
  }
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => ChatScreen(
        conversation: Conversation.nouvelle(
          logement: logement,
          voyageurId: moi.uid,
          voyageurNom: moi.displayName ?? '',
        ),
      ),
    ),
  );
}

/// On ne peut écrire qu'aux logements publiés par un vrai hôte.
bool peutContacter(Logement logement) => logement.hoteId.isNotEmpty;
