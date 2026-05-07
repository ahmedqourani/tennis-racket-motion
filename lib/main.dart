import 'package:flutter/material.dart';

import 'ui/home_page.dart';

void main() {
  runApp(const TennisRacketSimulatorApp());
}

class TennisRacketSimulatorApp extends StatelessWidget {
  const TennisRacketSimulatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF0B7A75),
      brightness: Brightness.light,
    );

    return MaterialApp(
      title: 'Tennis Racket Motion Simulator',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: const Color(0xFFF6F3EE),
        appBarTheme: AppBarTheme(
          backgroundColor: colorScheme.surface,
          foregroundColor: colorScheme.onSurface,
          elevation: 0,
        ),
      ),
      home: const HomePage(),
    );
  }
}
