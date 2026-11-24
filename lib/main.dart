import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/shell.dart';
import 'services/logement_service.dart';
import 'theme.dart';

Future<void> main() async {
  // Obligatoire avant d'utiliser Firebase.
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  LogementService.demarrer(); // charge les annonces publiées
  runApp(const GuineaStayApp());
}

class GuineaStayApp extends StatelessWidget {
  const GuineaStayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GuineaStay',
      debugShowCheckedModeBanner: false,
      theme: construireTheme(),
      home: const Shell(),
    );
  }
}
