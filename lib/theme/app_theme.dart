import 'package:material_ui/material_ui.dart';

class AppTheme {
  static const Color sage = Color(0xFF66856F);
  static const Color emerald = Color(0xFF39A879);

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: sage,
      brightness: Brightness.light,
      surface: const Color(0xFFFFFEFC),
    );
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'RobotoSlab',
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFF6F7F3),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFF6F7F3),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: Color(0xFFE8EBE5)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE2E7E0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE2E7E0)),
        ),
      ),
    );
  }

  static ThemeData get dark {
    final scheme = ColorScheme.fromSeed(
      seedColor: emerald,
      brightness: Brightness.dark,
      surface: const Color(0xFF1B211E),
    );
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'RobotoSlab',
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF111714),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF111714),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF1B211E),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: Color(0xFF303A34)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1B211E),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
