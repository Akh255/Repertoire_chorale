import 'package:flutter/material.dart';

import 'home_shell.dart';
import '../pages/admin_area.dart';

class ChoirRepertoireApp extends StatelessWidget {
  const ChoirRepertoireApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xff0f766e);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Répertoire Chorale Mont Sinai',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xfff7f7f3),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeShell(),
        '/admin': (context) => const Scaffold(body: AdminArea()),
      },
    );
  }
}
