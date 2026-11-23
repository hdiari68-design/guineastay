import 'package:flutter/material.dart';

import 'screens/shell.dart';
import 'theme.dart';

void main() => runApp(const GuineaStayApp());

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
