import 'package:flutter/material.dart';

import '../data/donnees_test.dart';
import '../services/logement_service.dart';
import '../services/reservation_service.dart';
import '../utils/format.dart';
import '../widgets/compteur.dart';
import '../widgets/infos_reservation.dart';
import '../widgets/logement_image.dart';
import 'resultats_screen.dart';

/// Écran RECHERCHE : destination, dates, voyageurs + filtres.
class RechercheScreen extends StatefulWidget {
  const RechercheScreen({super.key});

  @override
  State<RechercheScreen> createState() => _RechercheScreenState();
}

class _RechercheScreenState extends State<RechercheScreen> {
  final _destination = TextEditingController();
  DateTimeRange? _dates;
  int _voyageurs = 1;
  String? _type; // null = tous les types
  final Set<String> _equipements = {};
  double _noteMin = 0;
  bool _enCours = false; // vérification des disponibilités

  @override
  void dispose() {
    _destination.dispose();
    super.dispose();
  }

  Future<void> _choisirDates() async {
    final aujourdhui = DateUtils.dateOnly(DateTime.now());
    final plage = await showDateRangePicker(
      context: context,
      firstDate: aujourdhui,
      lastDate: aujourdhui.add(const Duration(days: 365)),
      initialDateRange: _dates,
      helpText: 'Dates du séjour',
    );
    if (plage != null && plage.duration.inDays >= 1) {
      setState(() => _dates = plage);
    }
  }

  Future<void> _rechercher() async {
    final texte = _destination.text.trim().toLowerCase();

    var resultats = LogementService.tous.value.where((l) {
      final lieuOk = texte.isEmpty ||
          l.ville.toLowerCase().contains(texte) ||
          l.quartier.toLowerCase().contains(texte);
      final typeOk = _type == null || l.type == _type;
      final equipOk = _equipements.every(l.equipements.contains);
      final noteOk = l.note >= _noteMin;
      final capaciteOk = l.voyageursMax >= _voyageurs;
      return lieuOk && typeOk && equipOk && noteOk && capaciteOk;
    }).toList();

    // Avec des dates : on garde seulement les logements LIBRES (comme Airbnb).
    final dates = _dates;
    if (dates != null) {
      setState(() => _enCours = true);
      try {
        final libres = await Future.wait(resultats.map((l) async {
          final occupees = await ReservationService.periodesOccupees(l.id);
          return !occupees.any((p) => ReservationService.chevauche(p, dates.start, dates.end));
        }));
        resultats = [
          for (var i = 0; i < resultats.length; i++)
            if (libres[i]) resultats[i],
        ];
      } catch (_) {
        // Si la vérification échoue (pas d'Internet...), on affiche tout :
        // la réservation sera de toute façon vérifiée au moment de réserver.
      } finally {
        if (mounted) setState(() => _enCours = false);
      }
      if (!mounted) return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultatsScreen(
          titre: texte.isEmpty ? 'Tous les logements' : _destination.text.trim(),
          resultats: resultats,
          arrivee: _dates?.start,
          depart: _dates?.end,
          voyageurs: _voyageurs,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          SizedBox(
            height: 160,
            child: Stack(
              fit: StackFit.expand,
              children: const [
                LogementImage(
                  source: 'assets/images/banniere_recherche.jpg',
                ),
                ColoredBox(color: Color(0x55000000)),
                Center(
                  child: Text('Rechercher un logement',
                      style: TextStyle(
                          color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 480), child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _destination,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _rechercher(),
                  decoration: const InputDecoration(
                    hintText: 'Destination (ex. Conakry, Ratoma, Labé)',
                    prefixIcon: Icon(Icons.place_outlined),
                  ),
                ),
                const SizedBox(height: 10),
                ChampInfo(
                  libelle: 'Dates du séjour',
                  valeur: _dates == null
                      ? 'Choisir'
                      : '${formaterDate(_dates!.start)} → ${formaterDate(_dates!.end)}',
                  onTap: _choisirDates,
                ),
                ChampInfo(
                  libelle: 'Nombre de voyageurs',
                  valeur: '$_voyageurs',
                  fin: Compteur(
                    valeur: _voyageurs,
                    onChange: (v) => setState(() => _voyageurs = v),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Filtres',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String?>(
                  initialValue: _type,
                  decoration: const InputDecoration(labelText: 'Type de logement'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Tous')),
                    for (final t in typesLogement) DropdownMenuItem(value: t, child: Text(t)),
                  ],
                  onChanged: (v) => setState(() => _type = v),
                ),
                const SizedBox(height: 12),
                const Text('Équipements'),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final e in tousEquipements)
                      FilterChip(
                        label: Text(e),
                        selected: _equipements.contains(e),
                        onSelected: (choisi) => setState(
                            () => choisi ? _equipements.add(e) : _equipements.remove(e)),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text('Note minimale : ${_noteMin == 0 ? 'toutes' : '${_noteMin.toStringAsFixed(1)} ★'}'),
                Slider(
                  value: _noteMin,
                  min: 0,
                  max: 5,
                  divisions: 10,
                  onChanged: (v) => setState(() => _noteMin = v),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: _enCours ? null : _rechercher,
                  icon: _enCours
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.search),
                  label: Text(_enCours ? 'Recherche des logements libres…' : 'Rechercher'),
                ),
              ],
            ),
          ))),
        ],
      ),
    );
  }
}
