import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../models/logement.dart';
import '../services/auth_service.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/bouton_contacter.dart';
import '../widgets/equipements.dart';
import '../widgets/logement_image.dart';
import 'connexion_screen.dart';
import 'reservation_screen.dart';

/// Écran DÉTAILS DU LOGEMENT.
class DetailsScreen extends StatelessWidget {
  final Logement logement;
  final DateTime? arrivee;
  final DateTime? depart;
  final int voyageurs;

  const DetailsScreen({
    super.key,
    required this.logement,
    this.arrivee,
    this.depart,
    this.voyageurs = 1,
  });

  @override
  Widget build(BuildContext context) {
    const titreSection = TextStyle(fontWeight: FontWeight.bold, fontSize: 18);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: Colors.white,
            actions: [
              ValueListenableBuilder<Set<String>>(
                valueListenable: favoris,
                builder: (context, ids, _) {
                  final estFavori = ids.contains(logement.id);
                  return IconButton.filled(
                    style: IconButton.styleFrom(backgroundColor: Colors.white),
                    onPressed: () => basculerFavori(logement.id),
                    icon: Icon(
                      estFavori ? Icons.favorite : Icons.favorite_border,
                      color: estFavori ? Colors.red : Colors.black,
                    ),
                  );
                },
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              // Plusieurs photos : on peut les faire défiler du doigt.
              background: logement.photos.length > 1
                  ? PageView(
                      children: [
                        for (final url in logement.photos) LogementImage(source: url),
                      ],
                    )
                  : LogementImage(source: logement.imageUrl),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(logement.titre,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.place_outlined, size: 18, color: Couleurs.texteSecondaire),
                    Text(' ${logement.lieu}   ',
                        style: const TextStyle(color: Couleurs.texteSecondaire)),
                    const Icon(Icons.star, size: 18, color: Colors.amber),
                    Text(' ${logement.noteTexte}'),
                  ]),
                  const SizedBox(height: 16),
                  LigneEquipements(
                    equipements: logement.equipements.take(3).toList(),
                    chambres: logement.chambres,
                  ),
                  const Divider(height: 32),
                  const Text('Description', style: titreSection),
                  const SizedBox(height: 8),
                  Text(logement.description, style: const TextStyle(height: 1.4)),
                  const Divider(height: 32),
                  const Text('Équipements populaires', style: titreSection),
                  const SizedBox(height: 12),
                  LigneEquipements(
                    equipements: logement.equipements,
                    chambres: logement.chambres,
                  ),
                  const SizedBox(height: 8),
                  Text('Jusqu\'à ${logement.voyageursMax} voyageurs',
                      style: const TextStyle(color: Couleurs.texteSecondaire)),
                  if (peutContacter(logement)) ...[
                    const Divider(height: 32),
                    const Text('Une question ?', style: titreSection),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => contacterHote(context, logement),
                      icon: const Icon(Icons.chat_bubble_outline),
                      label: const Text('Contacter l\'hôte'),
                    ),
                    const SizedBox(height: 16),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: Couleurs.grisClair)),
          ),
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${formaterPrix(logement.prixNuit)} / nuit',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  const Text('Annulation gratuite',
                      style: TextStyle(color: Couleurs.vert, fontSize: 13)),
                ],
              ),
              const Spacer(),
              FilledButton(
                // Taille fixe ici, car le bouton est dans une Row.
                style: FilledButton.styleFrom(minimumSize: const Size(150, 50)),
                onPressed: () async {
                  // Il faut être connecté pour réserver.
                  if (AuthService.actuel == null) {
                    final connecte = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(builder: (_) => const ConnexionScreen()),
                    );
                    if (connecte != true || !context.mounted) return;
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReservationScreen(
                        logement: logement,
                        arrivee: arrivee,
                        depart: depart,
                        voyageurs: voyageurs,
                      ),
                    ),
                  );
                },
                child: const Text('Réserver'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
