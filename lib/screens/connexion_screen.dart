import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme.dart';
import 'inscription_screen.dart';

/// Écran CONNEXION. Renvoie `true` (Navigator.pop) si la connexion a réussi.
class ConnexionScreen extends StatefulWidget {
  const ConnexionScreen({super.key});

  @override
  State<ConnexionScreen> createState() => _ConnexionScreenState();
}

class _ConnexionScreenState extends State<ConnexionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _motDePasse = TextEditingController();
  bool _cacher = true;
  bool _enCours = false;
  String? _erreur;

  @override
  void dispose() {
    _email.dispose();
    _motDePasse.dispose();
    super.dispose();
  }

  Future<void> _connecter() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _enCours = true;
      _erreur = null;
    });
    try {
      await AuthService.connecter(_email.text, _motDePasse.text);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      setState(() => _erreur = AuthService.messageErreur(e));
    } finally {
      if (mounted) setState(() => _enCours = false);
    }
  }

  Future<void> _motDePasseOublie() async {
    final messager = ScaffoldMessenger.of(context);
    if (!_email.text.contains('@')) {
      messager.showSnackBar(const SnackBar(
          content: Text('Écris d\'abord ton adresse e-mail dans le champ.')));
      return;
    }
    try {
      await AuthService.reinitialiserMotDePasse(_email.text);
      messager.showSnackBar(const SnackBar(
          content: Text('E-mail envoyé ! Regarde ta boîte de réception (et les spams).')));
    } catch (e) {
      messager.showSnackBar(SnackBar(content: Text(AuthService.messageErreur(e))));
    }
  }

  Future<void> _allerInscription() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const InscriptionScreen()),
    );
    if (ok == true && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Connexion')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420), // joli aussi sur le web
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(24),
              shrinkWrap: true,
              children: [
                Image.asset('assets/images/logo.jpeg', height: 120),
                const SizedBox(height: 16),
                const Text('Bon retour parmi nous !',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  decoration: const InputDecoration(
                    labelText: 'Adresse e-mail',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (v) =>
                      (v == null || !v.contains('@')) ? 'E-mail invalide' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _motDePasse,
                  obscureText: _cacher,
                  autofillHints: const [AutofillHints.password],
                  onFieldSubmitted: (_) => _connecter(),
                  decoration: InputDecoration(
                    labelText: 'Mot de passe',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(_cacher ? Icons.visibility : Icons.visibility_off),
                      onPressed: () => setState(() => _cacher = !_cacher),
                    ),
                  ),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Mot de passe obligatoire' : null,
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _motDePasseOublie,
                    child: const Text('Mot de passe oublié ?'),
                  ),
                ),
                if (_erreur != null) ...[
                  Text(_erreur!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 8),
                ],
                FilledButton(
                  onPressed: _enCours ? null : _connecter,
                  child: _enCours
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5, color: Colors.white),
                        )
                      : const Text('Se connecter'),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Pas encore de compte ?',
                        style: TextStyle(color: Couleurs.texteSecondaire)),
                    TextButton(
                      onPressed: _allerInscription,
                      child: const Text('Créer un compte'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
