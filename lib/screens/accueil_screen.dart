import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../services/logement_service.dart';
import '../theme.dart';
import '../widgets/carte_logement.dart';
import '../widgets/logement_image.dart';
import 'resultats_screen.dart';

/// Écran ACCUEIL de la maquette Figma.
class AccueilScreen extends StatelessWidget {
  const AccueilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const _Banniere(),
          const SizedBox(height: 16),
          const _Categories(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Text(
              'Logements populaires',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          // Se met à jour tout seul quand une annonce est publiée.
          ValueListenableBuilder(
            valueListenable: LogementService.tous,
            builder: (context, logements, _) => GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              // S'adapte à la largeur : 2 colonnes sur téléphone, plus sur le web.
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 260,
                mainAxisSpacing: 16,
                crossAxisSpacing: 12,
                childAspectRatio: 0.8,
              ),
              itemCount: logements.length,
              itemBuilder: (context, i) => CarteLogement(logement: logements[i]),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _Banniere extends StatelessWidget {
  const _Banniere();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 260,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const LogementImage(
            source: 'assets/images/banniere_accueil.jpg',
          ),
          // Voile sombre pour que le texte blanc soit lisible.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x99000000), Color(0x33000000)],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Image.asset('assets/images/logo.jpeg', height: 44),
                ),
                const Spacer(),
                const Text(
                  'Des séjours inoubliables\nen Guinée',
                  style: TextStyle(
                      color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                ),
                const Text(
                  'Maisons, appartements, chambres et plus encore',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 12),
                // Barre de recherche : ouvre l'onglet Recherche.
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(30),
                    onTap: () => ongletActif.value = 1,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text('Où souhaitez-vous séjourner ?',
                                style: TextStyle(color: Couleurs.texteSecondaire)),
                          ),
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: Couleurs.bleu,
                            child: Icon(Icons.search, color: Colors.white, size: 18),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Categories extends StatelessWidget {
  const _Categories();

  @override
  Widget build(BuildContext context) {
    const categories = [
      ('Maison', 'Maisons', Icons.house_outlined),
      ('Appartement', 'Appartements', Icons.apartment),
      ('Chambre', 'Chambres', Icons.bed_outlined),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        for (final (type, libelle, icone) in categories)
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ResultatsScreen(
                  titre: libelle,
                  resultats: LogementService.tous.value.where((l) => l.type == type).toList(),
                ),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  Icon(icone, size: 32, color: Couleurs.bleu),
                  const SizedBox(height: 4),
                  Text(libelle),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
