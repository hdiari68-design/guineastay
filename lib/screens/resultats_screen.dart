import 'package:flutter/material.dart';

import '../models/logement.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/ligne_logement.dart';

/// Écran RÉSULTAT DE RECHERCHE : "Conakry — du 12-20 déc."
class ResultatsScreen extends StatelessWidget {
  final String titre;
  final List<Logement> resultats;
  final DateTime? arrivee;
  final DateTime? depart;
  final int voyageurs;

  const ResultatsScreen({
    super.key,
    required this.titre,
    required this.resultats,
    this.arrivee,
    this.depart,
    this.voyageurs = 1,
  });

  @override
  Widget build(BuildContext context) {
    final sousTitre = (arrivee != null && depart != null)
        ? 'du ${formaterPlage(arrivee!, depart!)} · $voyageurs voyageur${voyageurs > 1 ? 's' : ''}'
        : '${resultats.length} logement${resultats.length > 1 ? 's' : ''}';

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titre, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(sousTitre,
                style: const TextStyle(fontSize: 13, color: Couleurs.texteSecondaire)),
          ],
        ),
      ),
      body: resultats.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  arrivee != null
                      ? 'Aucun logement libre à ces dates.\nEssaie d\'autres dates ou enlève quelques filtres.'
                      : 'Aucun logement ne correspond à ta recherche.\nEssaie d\'enlever quelques filtres.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView.separated(
              itemCount: resultats.length,
              separatorBuilder: (_, __) => const Divider(indent: 16, endIndent: 16),
              itemBuilder: (context, i) => LigneLogement(
                logement: resultats[i],
                arrivee: arrivee,
                depart: depart,
                voyageurs: voyageurs,
              ),
            ),
    );
  }
}
