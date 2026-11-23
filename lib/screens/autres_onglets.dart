import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../data/donnees_test.dart';
import '../models/reservation.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/ligne_logement.dart';
import '../widgets/logement_image.dart';

/// Onglet FAVORIS
class FavorisScreen extends StatelessWidget {
  const FavorisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes favoris')),
      body: ValueListenableBuilder<Set<String>>(
        valueListenable: favoris,
        builder: (context, ids, _) {
          final liste = logementsTest.where((l) => ids.contains(l.id)).toList();
          if (liste.isEmpty) {
            return const _Vide(
              icone: Icons.favorite_border,
              texte: 'Touche le ♥ sur un logement pour l\'ajouter ici.',
            );
          }
          return ListView(children: [for (final l in liste) LigneLogement(logement: l)]);
        },
      ),
    );
  }
}

/// Onglet RÉSERVATIONS
class MesReservationsScreen extends StatelessWidget {
  const MesReservationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes réservations')),
      body: ValueListenableBuilder<List<Reservation>>(
        valueListenable: mesReservations,
        builder: (context, liste, _) {
          if (liste.isEmpty) {
            return const _Vide(
              icone: Icons.calendar_month_outlined,
              texte: 'Aucune réservation pour le moment.',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: liste.length,
            itemBuilder: (context, i) {
              final r = liste[liste.length - 1 - i]; // la plus récente en haut
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(10),
                  leading: LogementImage(
                    source: r.logement.imageUrl,
                    largeur: 70,
                    hauteur: 70,
                    rayon: BorderRadius.circular(8),
                  ),
                  title: Text(r.logement.titre,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    '${formaterPlage(r.arrivee, r.depart)} · ${r.voyageurs} voyageur(s)\n${r.moyenPaiement}',
                  ),
                  isThreeLine: true,
                  trailing: Text(formaterPrix(r.total),
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// Onglet PROFIL (la connexion arrive à l'étape 2 avec le backend).
class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Image.asset('assets/images/logo.jpeg', height: 160),
            const SizedBox(height: 24),
            const Text('Connecte-toi pour réserver et publier tes logements.',
                textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Connexion : prochaine étape (backend)')),
              ),
              child: const Text('Se connecter'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Inscription : prochaine étape (backend)')),
              ),
              child: const Text('Créer un compte'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Vide extends StatelessWidget {
  final IconData icone;
  final String texte;

  const _Vide({required this.icone, required this.texte});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 64, color: Couleurs.texteSecondaire),
            const SizedBox(height: 12),
            Text(texte, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
