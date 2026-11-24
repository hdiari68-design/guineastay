import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../models/conversation.dart';
import '../models/reservation.dart';
import '../services/auth_service.dart';
import '../services/logement_service.dart';
import '../services/message_service.dart';
import '../services/reservation_service.dart';
import '../theme.dart';
import '../widgets/carte_reservation.dart';
import '../widgets/ligne_logement.dart';
import 'connexion_screen.dart';
import 'conversations_screen.dart';
import 'inscription_screen.dart';
import 'mes_annonces_screen.dart';
import 'publier_screen.dart';
import 'reservations_recues_screen.dart';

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
          final liste = LogementService.tous.value.where((l) => ids.contains(l.id)).toList();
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

/// Onglet RÉSERVATIONS (lues dans Firestore, en direct).
class MesReservationsScreen extends StatelessWidget {
  const MesReservationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes réservations')),
      body: StreamBuilder<User?>(
        stream: AuthService.utilisateur,
        builder: (context, auth) {
          final user = auth.data;
          if (user == null) {
            return const _Vide(
              icone: Icons.lock_outline,
              texte: 'Connecte-toi (onglet Profil) pour voir tes réservations.',
            );
          }
          return StreamBuilder<List<Reservation>>(
            stream: ReservationService.duVoyageur(user.uid),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text('Erreur : ${snapshot.error}'));
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final liste = snapshot.data!;
              if (liste.isEmpty) {
                return const _Vide(
                  icone: Icons.calendar_month_outlined,
                  texte: 'Aucune réservation pour le moment.',
                );
              }
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [for (final r in liste) CarteReservation(reservation: r)],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// Onglet PROFIL : invite à se connecter, ou affiche le compte connecté.
class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      // Se redessine tout seul à chaque connexion / déconnexion.
      body: StreamBuilder<User?>(
        stream: AuthService.utilisateur,
        builder: (context, snapshot) {
          final user = snapshot.data;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: ListView(
                padding: const EdgeInsets.all(24),
                shrinkWrap: true,
                children: user == null
                    ? _invite(context)
                    : _compte(context, user),
              ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _invite(BuildContext context) => [
        Image.asset('assets/images/logo.jpeg', height: 160),
        const SizedBox(height: 24),
        const Text('Connecte-toi pour réserver et publier tes logements.',
            textAlign: TextAlign.center),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ConnexionScreen()),
          ),
          child: const Text('Se connecter'),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const InscriptionScreen()),
          ),
          child: const Text('Créer un compte'),
        ),
      ];

  List<Widget> _compte(BuildContext context, User user) {
    final nom = user.displayName ?? 'Voyageur';
    return [
      CircleAvatar(
        radius: 44,
        backgroundColor: Couleurs.bleu,
        child: Text(
          nom.isNotEmpty ? nom[0].toUpperCase() : '?',
          style: const TextStyle(fontSize: 36, color: Colors.white),
        ),
      ),
      const SizedBox(height: 12),
      Text(nom,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      Text(user.email ?? '',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Couleurs.texteSecondaire)),
      const SizedBox(height: 24),
      FilledButton.icon(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PublierScreen()),
        ),
        icon: const Icon(Icons.add_home_outlined),
        label: const Text('Publier un logement'),
      ),
      const SizedBox(height: 8),
      // Messages, avec le nombre de conversations non lues.
      StreamBuilder<List<Conversation>>(
        stream: MessageService.mesConversations(user.uid),
        builder: (context, snapshot) {
          final nonLues =
              (snapshot.data ?? []).where((c) => c.nonLuPour(user.uid)).length;
          return ListTile(
            leading: Badge(
              isLabelVisible: nonLues > 0,
              label: Text('$nonLues'),
              child: const Icon(Icons.chat_bubble_outline),
            ),
            title: const Text('Messages'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ConversationsScreen()),
            ),
          );
        },
      ),
      ListTile(
        leading: const Icon(Icons.home_work_outlined),
        title: const Text('Mes annonces (hôte)'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MesAnnoncesScreen()),
        ),
      ),
      ListTile(
        leading: const Icon(Icons.inbox_outlined),
        title: const Text('Réservations reçues (hôte)'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ReservationsRecuesScreen()),
        ),
      ),
      ListTile(
        leading: const Icon(Icons.calendar_month_outlined),
        title: const Text('Mes réservations'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => ongletActif.value = 3,
      ),
      ListTile(
        leading: const Icon(Icons.favorite_border),
        title: const Text('Mes favoris'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => ongletActif.value = 2,
      ),
      const Divider(),
      ListTile(
        leading: const Icon(Icons.logout, color: Colors.red),
        title: const Text('Se déconnecter', style: TextStyle(color: Colors.red)),
        onTap: AuthService.deconnecter,
      ),
    ];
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
