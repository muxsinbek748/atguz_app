import 'package:material_ui/material_ui.dart';

/// Web ilovadagi ranglar (`public/assets/css/style.css`) bilan bir xil.
class AtgColors {
  static const primary = Color(0xFF5B5BF0);
  static const primaryDeep = Color(0xFF4B3FF2);
  static const purple = Color(0xFFA855F7);
  static const bg = Color(0xFFF3F4F8);
  static const card = Colors.white;
  static const text = Color(0xFF1C2033);
  static const sub = Color(0xFF7D8296);
  static const green = Color(0xFF22C55E);
  static const red = Color(0xFFEF4444);
  static const orange = Color(0xFFF59E0B);
  static const blue = Color(0xFF3B82F6);
  static const border = Color(0xFFE7E9F1);

  static const indigoSoft = Color(0xFFEEF0FF);
  static const blueSoft = Color(0xFFE7F0FF);
  static const greenSoft = Color(0xFFE7F9EE);
  static const orangeSoft = Color(0xFFFEF3E2);
  static const purpleSoft = Color(0xFFF6ECFF);
  static const redSoft = Color(0xFFFEF2F2);

  static const darkBg = Color(0xFF111318);
  static const darkCard = Color(0xFF1A1D27);
  static const darkBorder = Color(0xFF2A2D3A);
  static const darkText = Color(0xFFE4E6EF);
  static const darkSub = Color(0xFF8B8FA3);

  /// Soft fon rangi (web `--*-soft`).
  static Color soft(Color c, bool dark) {
    if (!dark) {
      if (c == blue) return blueSoft;
      if (c == green) return greenSoft;
      if (c == orange) return orangeSoft;
      if (c == purple) return purpleSoft;
      if (c == red) return redSoft;
      return indigoSoft;
    }
    if (c == blue) return const Color(0xFF172554);
    if (c == green) return const Color(0xFF14532D);
    if (c == orange) return const Color(0xFF451A03);
    if (c == purple) return const Color(0xFF3B0764);
    if (c == red) return const Color(0xFF450A0A);
    return const Color(0xFF1E1B4B);
  }
}

const brandGradient = LinearGradient(
  colors: [AtgColors.primary, AtgColors.purple],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

/// Web `.nav-item.active` gradienti.
const navGradient = LinearGradient(
  colors: [AtgColors.primary, AtgColors.primaryDeep],
);

/// Web `.bar-fill` gradienti.
const barGradient = LinearGradient(
  colors: [AtgColors.primary, AtgColors.blue],
);

ThemeData buildTheme(bool dark) {
  final scheme = ColorScheme.fromSeed(
    seedColor: AtgColors.primary,
    brightness: dark ? Brightness.dark : Brightness.light,
  );
  final surface = dark ? AtgColors.darkCard : Colors.white;
  final borderColor = dark ? AtgColors.darkBorder : AtgColors.border;

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme.copyWith(
      primary: AtgColors.primary,
      surface: surface,
    ),
    // Mavsum foni (`SeasonBackground`) ko'rinishi uchun shaffof.
    scaffoldBackgroundColor: Colors.transparent,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: dark ? AtgColors.darkText : AtgColors.text,
      elevation: 0,
      centerTitle: false,
    ),
    textTheme: ThemeData(
      brightness: dark ? Brightness.dark : Brightness.light,
    ).textTheme.apply(
          bodyColor: dark ? AtgColors.darkText : AtgColors.text,
          displayColor: dark ? AtgColors.darkText : AtgColors.text,
        ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AtgColors.primary, width: 2),
      ),
    ),
    dividerColor: borderColor,
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
