import 'dart:async';

import 'package:flutter/material.dart';

import '../models/conversation.dart';
import '../services/auth_service.dart';
import '../services/message_service.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/logement_image.dart';

/// Écran DISCUSSION entre le voyageur et l'hôte.
class ChatScreen extends StatefulWidget {
  final Conversation conversation;

  const ChatScreen({super.key, required this.conversation});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _texte = TextEditingController();
  final String _moi = AuthService.actuel!.uid;

  List<Message> _messages = [];
  StreamSubscription<List<Message>>? _abonnement;
  bool _envoiEnCours = false;

  Conversation get _c => widget.conversation;

  @override
  void initState() {
    super.initState();
    _abonnement = MessageService.messages(_c.id).listen(
      (liste) {
        setState(() => _messages = liste);
        // J'ai l'écran ouvert : je lis les nouveaux messages.
        MessageService.marquerLu(_c, _moi);
      },
      onError: (_) {}, // conversation pas encore créée : liste vide
    );
  }

  @override
  void dispose() {
    _abonnement?.cancel();
    _texte.dispose();
    super.dispose();
  }

  Future<void> _envoyer() async {
    final texte = _texte.text.trim();
    if (texte.isEmpty || _envoiEnCours) return;

    setState(() => _envoiEnCours = true);
    try {
      await MessageService.envoyer(_c, _moi, texte);
      _texte.clear();
      // 1er message : la conversation vient d'être créée, on se réabonne.
      if (_messages.isEmpty) {
        await _abonnement?.cancel();
        _abonnement = MessageService.messages(_c.id).listen(
          (liste) => setState(() => _messages = liste),
          onError: (_) {},
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Message non envoyé : $e')));
      }
    } finally {
      if (mounted) setState(() => _envoiEnCours = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 0,
        title: Row(
          children: [
            LogementImage(
              source: _c.logementImage,
              largeur: 40,
              hauteur: 40,
              rayon: BorderRadius.circular(20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_c.titrePour(_moi),
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(_c.sousTitrePour(_moi),
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, color: Couleurs.texteSecondaire)),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Column(
            children: [
              Expanded(
                child: _messages.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Text(
                            _c.estVoyageur(_moi)
                                ? 'Pose ta question à l\'hôte : disponibilités, accès, '
                                    'quartier…'
                                : 'Aucun message pour le moment.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Couleurs.texteSecondaire),
                          ),
                        ),
                      )
                    : ListView.builder(
                        reverse: true, // le plus récent en bas, comme WhatsApp
                        padding: const EdgeInsets.all(12),
                        itemCount: _messages.length,
                        itemBuilder: (context, i) =>
                            _bulle(_messages[_messages.length - 1 - i]),
                      ),
              ),
              _zoneSaisie(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bulle(Message m) {
    final deMoi = m.expediteurId == _moi;
    return Align(
      alignment: deMoi ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 420),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
        decoration: BoxDecoration(
          color: deMoi ? Couleurs.bleu : Couleurs.grisClair,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(deMoi ? 16 : 4),
            bottomRight: Radius.circular(deMoi ? 4 : 16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(m.texte,
                style: TextStyle(color: deMoi ? Colors.white : Colors.black, fontSize: 15)),
            const SizedBox(height: 2),
            Text(formaterMoment(m.envoyeLe),
                style: TextStyle(
                    color: deMoi ? Colors.white70 : Couleurs.texteSecondaire, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _zoneSaisie() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _texte,
                minLines: 1,
                maxLines: 4,
                maxLength: 2000,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _envoyer(),
                decoration: const InputDecoration(
                  hintText: 'Écris ton message…',
                  counterText: '',
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: _envoiEnCours ? null : _envoyer,
              icon: _envoiEnCours
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.send),
            ),
          ],
        ),
      ),
    );
  }
}
