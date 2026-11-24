import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/reservation.dart';
import '../services/auth_service.dart';
import '../services/reservation_service.dart';
import '../theme.dart';
import '../utils/format.dart';
import 'confirmation_screen.dart';

enum MoyenPaiement {
  carte('Carte bancaire (Visa)', Icons.credit_card),
  orange('Orange Money', Icons.phone_android),
  mtn('MTN Mobile Money', Icons.phone_android),
  surPlace('Paiement sur place', Icons.payments_outlined);

  const MoyenPaiement(this.libelle, this.icone);
  final String libelle;
  final IconData icone;

  bool get estMobileMoney => this == orange || this == mtn;
}

/// Écran PAIEMENT SÉCURISÉ.
///
/// ⚠️ Pour l'instant le paiement est SIMULÉ. Plus tard, on passera par un
/// prestataire (ex. CinetPay, Stripe...) : on n'enregistre JAMAIS les numéros
/// de carte nous-mêmes.
class PaiementScreen extends StatefulWidget {
  final Reservation reservation;

  const PaiementScreen({super.key, required this.reservation});

  @override
  State<PaiementScreen> createState() => _PaiementScreenState();
}

class _PaiementScreenState extends State<PaiementScreen> {
  final _formKey = GlobalKey<FormState>();
  MoyenPaiement _moyen = MoyenPaiement.carte;
  bool _enCours = false;

  Future<void> _payer() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _enCours = true);
    try {
      // Le paiement est encore SIMULÉ : on enregistre directement la réservation.
      final user = AuthService.actuel!;
      final confirmee = await ReservationService.creer(widget.reservation.copier(
        moyenPaiement: _moyen.libelle,
        voyageurId: user.uid,
        voyageurNom: user.displayName ?? '',
      ));
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => ConfirmationScreen(reservation: confirmee)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e is DatesIndisponibles
              ? e.toString() // quelqu'un a réservé ces dates entre-temps
              : 'La réservation a échoué : $e'),
        ),
      );
    } finally {
      if (mounted) setState(() => _enCours = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = formaterPrix(widget.reservation.total);

    return Scaffold(
      appBar: AppBar(title: const Text('Paiement sécurisé')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Choisir un moyen de paiement',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            for (final m in MoyenPaiement.values) _optionPaiement(m),
            const SizedBox(height: 16),
            if (_moyen == MoyenPaiement.carte) ..._champsCarte(),
            if (_moyen.estMobileMoney) ..._champsMobileMoney(),
            if (_moyen == MoyenPaiement.surPlace)
              const Text(
                'Vous paierez directement l\'hôte à votre arrivée.',
                style: TextStyle(color: Couleurs.texteSecondaire),
              ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _enCours ? null : _payer,
            child: _enCours
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                  )
                : Text(_moyen == MoyenPaiement.surPlace ? 'Confirmer la réservation' : 'Payer $total'),
          ),
        ),
      ),
    );
  }

  Widget _optionPaiement(MoyenPaiement m) {
    final choisi = m == _moyen;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: () => setState(() => _moyen = m),
        leading: Icon(m.icone, color: Couleurs.bleu),
        title: Text(m.libelle, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: Icon(
          choisi ? Icons.radio_button_checked : Icons.radio_button_off,
          color: choisi ? Couleurs.bleu : Couleurs.texteSecondaire,
        ),
        tileColor: Couleurs.grisClair,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: choisi ? Couleurs.bleu : Colors.transparent, width: 2),
        ),
      ),
    );
  }

  List<Widget> _champsCarte() => [
        const Text('Informations de la carte',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 12),
        TextFormField(
          decoration: const InputDecoration(labelText: 'Numéro de la carte'),
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(16),
          ],
          validator: (v) =>
              (v == null || v.length != 16) ? 'Le numéro doit avoir 16 chiffres' : null,
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                decoration: const InputDecoration(labelText: 'Expiration (MM/AA)'),
                keyboardType: TextInputType.datetime,
                inputFormatters: [LengthLimitingTextInputFormatter(5)],
                validator: (v) => RegExp(r'^(0[1-9]|1[0-2])/\d{2}$').hasMatch(v ?? '')
                    ? null
                    : 'Format MM/AA',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                decoration: const InputDecoration(labelText: 'CVV'),
                keyboardType: TextInputType.number,
                obscureText: true,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(3),
                ],
                validator: (v) => (v == null || v.length != 3) ? '3 chiffres' : null,
              ),
            ),
          ],
        ),
      ];

  List<Widget> _champsMobileMoney() => [
        Text('Numéro ${_moyen.libelle}',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 12),
        TextFormField(
          // La clé force Flutter à recréer le champ quand on change Orange <-> MTN.
          key: ValueKey(_moyen),
          decoration: const InputDecoration(
            labelText: 'Numéro de téléphone',
            prefixText: '+224 ',
          ),
          keyboardType: TextInputType.phone,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(9),
          ],
          // Numéros mobiles guinéens : 9 chiffres commençant par 6.
          validator: (v) =>
              RegExp(r'^6\d{8}$').hasMatch(v ?? '') ? null : 'Ex. 620 00 00 00 (9 chiffres)',
        ),
      ];
}
