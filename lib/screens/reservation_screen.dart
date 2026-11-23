import 'package:flutter/material.dart';

import '../models/logement.dart';
import '../models/reservation.dart';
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

  @override
  void initState() {
    super.initState();
    final demain = DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 1));
    _arrivee = widget.arrivee ?? demain;
    _depart = widget.depart ?? _arrivee.add(const Duration(days: 5));
    // On ne dépasse pas la capacité du logement.
    _voyageurs = widget.voyageurs.clamp(1, widget.logement.voyageursMax).toInt();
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
      initialDateRange: DateTimeRange(start: _arrivee, end: _depart),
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
          const SizedBox(height: 16),
          DetailPrix(reservation: _reservation),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => PaiementScreen(reservation: _reservation)),
            ),
            child: const Text('Continuer vers le paiement'),
          ),
        ),
      ),
    );
  }
}
