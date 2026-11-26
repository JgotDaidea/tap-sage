import 'package:flutter/material.dart';

import 'pages/tap_game_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tap Sage',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF9B87FF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const TapGamePage(),
    );
  }
}
