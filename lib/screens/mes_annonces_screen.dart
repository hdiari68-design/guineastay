import 'package:flutter/material.dart';

import '../models/logement.dart';
import '../services/auth_service.dart';
import '../services/logement_service.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/logement_image.dart';
import 'details_screen.dart';
import 'publier_screen.dart';

/// Écran HÔTE : la liste de ses annonces, avec Modifier / Supprimer.
class MesAnnoncesScreen extends StatelessWidget {
  const MesAnnoncesScreen({super.key});

  Future<void> _supprimer(BuildContext context, Logement l) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer l\'annonce ?'),
        content: Text('« ${l.titre} » ne sera plus visible sur GuineaStay. '
            'Cette action est définitive.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Colors.red, minimumSize: const Size(100, 40)),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    final messager = ScaffoldMessenger.of(context);
    try {
      await LogementService.supprimer(l);
      messager.showSnackBar(const SnackBar(content: Text('Annonce supprimée.')));
    } catch (e) {
      messager.showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = AuthService.actuel!.uid;

    return Scaffold(
      appBar: AppBar(title: const Text('Mes annonces')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PublierScreen()),
        ),
        icon: const Icon(Icons.add_home_outlined),
        label: const Text('Nouvelle annonce'),
      ),
      body: StreamBuilder<List<Logement>>(
        stream: LogementService.deLHote(uid),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Erreur : ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final annonces = snapshot.data!;
          if (annonces.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Tu n\'as encore publié aucun logement.\n'
                  'Touche « Nouvelle annonce » pour commencer.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Couleurs.texteSecondaire),
                ),
              ),
            );
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96), // place pour le bouton
                children: [
                  for (final l in annonces)
                    Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => DetailsScreen(logement: l)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  LogementImage(
                                    source: l.imageUrl,
                                    largeur: 90,
                                    hauteur: 90,
                                    rayon: BorderRadius.circular(8),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(l.titre,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold, fontSize: 16)),
                                        Text(l.lieu,
                                            style: const TextStyle(
                                                color: Couleurs.texteSecondaire)),
                                        const SizedBox(height: 4),
                                        Text('${formaterPrix(l.prixNuit)} / nuit · '
                                            '${l.photos.length} photo${l.photos.length > 1 ? 's' : ''}'),
                                        Text('${l.type} · ${l.chambres} chambre'
                                            '${l.chambres > 1 ? 's' : ''} · '
                                            '${l.voyageursMax} voyageurs max'),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    onPressed: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) => PublierScreen(logement: l)),
                                    ),
                                    icon: const Icon(Icons.edit_outlined),
                                    label: const Text('Modifier'),
                                  ),
                                  TextButton.icon(
                                    onPressed: () => _supprimer(context, l),
                                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                                    icon: const Icon(Icons.delete_outline),
                                    label: const Text('Supprimer'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
