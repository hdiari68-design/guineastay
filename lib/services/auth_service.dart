import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Tout ce qui touche aux comptes : inscription, connexion, déconnexion.
/// Les écrans appellent ces fonctions au lieu de parler à Firebase directement.
class AuthService {
  AuthService._();

  static final _auth = FirebaseAuth.instance;
  static final _db = FirebaseFirestore.instance;

  /// Prévient l'app à chaque connexion / déconnexion.
  static Stream<User?> get utilisateur => _auth.authStateChanges();

  /// L'utilisateur connecté (null si personne n'est connecté).
  static User? get actuel => _auth.currentUser;

  /// Crée le compte (Authentication) + sa fiche (Firestore, collection "utilisateurs").
  static Future<void> inscrire({
    required String nom,
    required String email,
    required String telephone,
    required String motDePasse,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: motDePasse,
    );
    final user = cred.user!;
    await user.updateDisplayName(nom.trim());

    await _db.collection('utilisateurs').doc(user.uid).set({
      'nom': nom.trim(),
      'email': email.trim(),
      'telephone': telephone.replaceAll(' ', ''),
      'role': 'voyageur', // plus tard : 'hote' pour ceux qui publient des logements
      'creeLe': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> connecter(String email, String motDePasse) =>
      _auth.signInWithEmailAndPassword(email: email.trim(), password: motDePasse);

  static Future<void> reinitialiserMotDePasse(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  static Future<void> deconnecter() => _auth.signOut();

  /// Transforme les codes d'erreur Firebase (en anglais) en messages clairs.
  static String messageErreur(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-email':
          return 'Adresse e-mail invalide.';
        case 'email-already-in-use':
          return 'Un compte existe déjà avec cet e-mail.';
        case 'weak-password':
          return 'Mot de passe trop faible (6 caractères minimum).';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'E-mail ou mot de passe incorrect.';
        case 'too-many-requests':
          return 'Trop de tentatives. Réessaie dans quelques minutes.';
        case 'network-request-failed':
          return 'Pas de connexion Internet.';
        default:
          return 'Erreur : ${e.message ?? e.code}';
      }
    }
    return 'Une erreur est survenue. Réessaie.';
  }
}
