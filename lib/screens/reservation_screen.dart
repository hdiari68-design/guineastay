import 'package:flutter/material.dart';

import '../models/logement.dart';
import '../models/reservation.dart';
import '../services/reservation_service.dart';
import '../utils/format.dart';
import '../widgets/compteur.dart';
import '../widgets/infos_reservation.dart';
import 'paiement_screen.dart';

/// Écran RÉSERVATION : dates, voyageurs, détail du prix.
class ReservationScreen extends StatefulWidget {
  final Logement logement;
  final DateTime? arrivee;
  final DateTime? depart;
  final int voyageurs;

  const ReservationScreen({
    super.key,
    required this.logement,
    this.arrivee,
    this.depart,
    this.voyageurs = 1,
  });

  @override
  State<ReservationScreen> createState() => _ReservationScreenState();
}

class _ReservationScreenState extends State<ReservationScreen> {
  late DateTime _arrivee;
  late DateTime _depart;
  late int _voyageurs;

  /// Périodes déjà réservées (null = en cours de chargement).
  List<DateTimeRange>? _occupees;

  @override
  void initState() {
    super.initState();
    final demain = DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 1));
    _arrivee = widget.arrivee ?? demain;
    _depart = widget.depart ?? _arrivee.add(const Duration(days: 5));
    // On ne dépasse pas la capacité du logement.
    _voyageurs = widget.voyageurs.clamp(1, widget.logement.voyageursMax).toInt();
    _chargerDisponibilites();
  }

  Future<void> _chargerDisponibilites() async {
    try {
      final periodes = await ReservationService.periodesOccupees(widget.logement.id);
      if (mounted) setState(() => _occupees = periodes);
    } catch (_) {
      if (mounted) setState(() => _occupees = []); // on vérifiera au paiement
    }
  }

  /// Les dates choisies sont-elles libres ?
  bool get _datesLibres => !(_occupees ?? [])
      .any((p) => ReservationService.chevauche(p, _arrivee, _depart));

  /// Pour le calendrier : peut-on choisir ce jour ?
  bool _jourChoisissable(DateTime jour, DateTime? debut, DateTime? fin) {
    final occupees = _occupees ?? [];
    final choixDuDepart =
        debut != null && jour.isAfter(debut) && (fin == null || !jour.isAfter(fin));
    if (choixDuDepart) {
      // Le séjour [debut, jour[ ne doit toucher aucune période réservée.
      return !occupees.any((p) => ReservationService.chevauche(p, debut, jour));
    }
    // Choix de l'arrivée : le jour ne doit pas être dans une période réservée.
    return !occupees.any((p) => !jour.isBefore(p.start) && jour.isBefore(p.end));
  }

  Reservation get _reservation => Reservation(
        logement: widget.logement,
        arrivee: _arrivee,
        depart: _depart,
        voyageurs: _voyageurs,
      );

  Future<void> _choisirDates() async {
    final aujourdhui = DateUtils.dateOnly(DateTime.now());
    final plage = await showDateRangePicker(
      context: context,
      firstDate: _arrivee.isBefore(aujourdhui) ? _arrivee : aujourdhui,
      lastDate: aujourdhui.add(const Duration(days: 365)),
      // Si les dates actuelles sont prises, on ouvre le calendrier sans sélection.
      initialDateRange: _datesLibres ? DateTimeRange(start: _arrivee, end: _depart) : null,
      selectableDayPredicate: _jourChoisissable, // grise les dates déjà réservées
      helpText: 'Dates du séjour',
    );
    if (plage != null && plage.duration.inDays >= 1) {
      setState(() {
        _arrivee = plage.start;
        _depart = plage.end;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Votre réservation')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          EnteteLogement(reservation: _reservation),
          const SizedBox(height: 24),
          ChampInfo(libelle: "Date d'arrivée", valeur: formaterDate(_arrivee), onTap: _choisirDates),
          ChampInfo(libelle: 'Date de départ', valeur: formaterDate(_depart), onTap: _choisirDates),
          ChampInfo(
            libelle: 'Nombre de voyageurs',
            valeur: '$_voyageurs',
            fin: Compteur(
              valeur: _voyageurs,
              max: widget.logement.voyageursMax,
              onChange: (v) => setState(() => _voyageurs = v),
            ),
          ),
          if (_occupees != null && !_datesLibres)
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                children: [
                  Icon(Icons.event_busy, color: Colors.red),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Ces dates sont déjà réservées. Touche une date pour en choisir d\'autres '
                      '(les jours pris sont grisés).',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          DetailPrix(reservation: _reservation),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            // Bloqué pendant le chargement ou si les dates sont prises.
            onPressed: (_occupees == null || !_datesLibres)
                ? null
                : () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => PaiementScreen(reservation: _reservation)),
                    ),
            child: Text(_occupees == null
                ? 'Vérification des disponibilités…'
                : 'Continuer vers le paiement'),
          ),
        ),
      ),
    );
  }
}
