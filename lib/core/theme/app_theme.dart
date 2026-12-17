import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Light Mode Palette (Cool Milk page + Pure White cards/header)
  static const Color lightBgPage = Color(0xFFF4F7FC);
  static const Color lightBgSurface = Color(0xFFFFFFFF);
  static const Color lightBgSubtle = Color(0xFFF0F6FF);
  static const Color lightTextMain = Color(0xFF0F172A);
  static const Color lightTextMuted = Color(0xFF475569);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color bluePrimary = Color(0xFF1D4ED8);
  static const Color blueAccent = Color(0xFF2563EB);
  static const Color announcementBg = Color(0xFF1E3A8A);

  // Dark Mode Palette (from src/index.css)
  static const Color darkBgPage = Color(0xFF070D19);
  static const Color darkBgSurface = Color(0xFF0B1329);
  static const Color darkBgCard = Color(0xFF0F1C38);
  static const Color darkTextMain = Color(0xFFF8FAFC);
  static const Color darkTextMuted = Color(0xFF94A3B8);
  static const Color darkBorder = Color(0xFF1E293B);
  static const Color darkBluePrimary = Color(0xFF3B82F6);

  static TextTheme _buildTextTheme(TextTheme base, Color textColor) {
    final primaryFont = GoogleFonts.plusJakartaSans().fontFamily;
    final khmerFallback = GoogleFonts.kantumruyPro().fontFamily;
    return base.apply(
      bodyColor: textColor,
      displayColor: textColor,
      fontFamily: primaryFont,
      fontFamilyFallback: khmerFallback != null ? [khmerFallback] : null,
    );
  }

  static ThemeData light() {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: lightBgPage,
      colorScheme: const ColorScheme.light(
        primary: bluePrimary,
        secondary: blueAccent,
        surface: lightBgSurface,
        onPrimary: Colors.white,
        onSurface: lightTextMain,
        outline: lightBorder,
      ),
      textTheme: _buildTextTheme(base.textTheme, lightTextMain),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: lightTextMain,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: lightBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: lightBgSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: bluePrimary, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: bluePrimary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  static ThemeData dark() {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: darkBgPage,
      colorScheme: const ColorScheme.dark(
        primary: darkBluePrimary,
        secondary: Color(0xFF60A5FA),
        surface: darkBgSurface,
        onPrimary: Colors.white,
        onSurface: darkTextMain,
        outline: darkBorder,
      ),
      textTheme: _buildTextTheme(base.textTheme, darkTextMain),
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBgCard,
        foregroundColor: darkTextMain,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: darkBgCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: darkBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkBgSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: darkBluePrimary, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: blueAccent,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
