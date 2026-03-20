import 'package:flutter/material.dart';

import 'screens/auth/auth_gate.dart';

class ProfstarApp extends StatelessWidget {
  const ProfstarApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF080A0F),
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF63F5B0),
        secondary: Color(0xFF5EA9FF),
        surface: Color(0xFF121722),
      ),
      useMaterial3: true,
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        backgroundColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF141B27),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );

    return MaterialApp(
      title: 'PROFSTAR',
      debugShowCheckedModeBanner: false,
      theme: theme,

      // 💥 ВСЁ управление здесь
      home: const AuthGate(),
    );
  }
}