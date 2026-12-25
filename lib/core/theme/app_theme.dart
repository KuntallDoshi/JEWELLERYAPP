import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// White-label brand configuration so the demo can be rebranded per client in seconds.
abstract final class AppBrand {
  static const String name = 'AURELIA';
  static const String fullName = 'Aurelia Jewels';
  static const String tagline = 'FINE HERITAGE  •  MODERN CRAFT';
  static const String bisLicense = 'BIS Hallmarked · HUID Certified';
  static const String supportPhone = '+91 1800 102 9160';
  static const String whatsapp = '+91 98250 19160';
  static const String email = 'concierge@aureliajewels.in';
  static const String demoOtp = '123456';
}

/// Dual-tone luxury palette: Royal Obsidian Velvet × Warm Alabaster Ivory × Champagne Gold.
abstract final class AppColors {
  // Obsidian Dark Surfaces
  static const Color obsidian = Color(0xFF0E0D0B);
  static const Color obsidianRaised = Color(0xFF171511);
  static const Color obsidianCard = Color(0xFF1F1C16);
  static const Color obsidianBorder = Color(0xFF332D22);

  // Ivory Light Surfaces
  static const Color ivory = Color(0xFFFAF7F2);
  static const Color cream = Color(0xFFF2ECE1);
  static const Color card = Color(0xFFFFFFFF);
  static const Color sandBorder = Color(0xFFE6DEC9);

  // Champagne Royal Gold
  static const Color goldBright = Color(0xFFE8CE82);
  static const Color gold = Color(0xFFC9A24B);
  static const Color goldDeep = Color(0xFF9A7527);
  static const Color goldTint = Color(0xFFF8F1DF);

  // Semantic & Heritage Accents
  static const Color emerald = Color(0xFF14634F);
  static const Color emeraldBright = Color(0xFF23B584);
  static const Color emeraldTint = Color(0xFFE7F4EF);
  static const Color ruby = Color(0xFFA62B32);
  static const Color rubyTint = Color(0xFFFBECEE);
  static const Color silver = Color(0xFFC5CCD3);
  static const Color roseGold = Color(0xFFD69F8A);

  // Typography Ink
  static const Color ink = Color(0xFF1B1813);
  static const Color inkMuted = Color(0xFF6B6254);
  static const Color inkSubtle = Color(0xFF9B907E);
  static const Color inkOnDark = Color(0xFFF9F4EA);
  static const Color inkOnDarkMuted = Color(0xFFB5AA96);

  // Signature Gradients
  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFEDD690), Color(0xFFC9A24B), Color(0xFF9F7A29)],
  );

  static const LinearGradient obsidianGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1E1A13), Color(0xFF0E0D0B)],
  );

  static const LinearGradient cardGoldGlow = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF282217), Color(0xFF17140F), Color(0xFF100E0B)],
  );

  static const LinearGradient emeraldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1B5B4A), Color(0xFF0D2E25)],
  );

  static const LinearGradient rubyGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF5D1F28), Color(0xFF2B0E12)],
  );
}

/// Refined editorial typography pairing native Serif headlines with tabular sans body.
abstract final class AppText {
  static const String _serif = 'Georgia';

  static TextStyle display(
    double size, {
    Color color = AppColors.ink,
    FontWeight weight = FontWeight.w500,
    double letterSpacing = -0.3,
    double? height,
  }) => TextStyle(
    fontFamily: _serif,
    fontFamilyFallback: const ['Times New Roman', 'serif'],
    fontSize: size,
    fontWeight: weight,
    color: color,
    letterSpacing: letterSpacing,
    height: height ?? 1.15,
  );

  static TextStyle body(
    double size, {
    Color color = AppColors.ink,
    FontWeight weight = FontWeight.w400,
    double letterSpacing = 0.0,
    double? height,
    bool tabular = false,
  }) => TextStyle(
    fontSize: size,
    fontWeight: weight,
    color: color,
    letterSpacing: letterSpacing,
    height: height ?? 1.38,
    fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
  );

  static TextStyle eyebrow(
    String _, {
    double size = 10.5,
    Color color = AppColors.goldDeep,
  }) => TextStyle(
    fontSize: size,
    fontWeight: FontWeight.w700,
    color: color,
    letterSpacing: 1.8,
    height: 1.2,
  );

  static TextStyle overline({
    double size = 10.5,
    Color color = AppColors.gold,
    double letterSpacing = 1.8,
  }) => TextStyle(
    fontSize: size,
    fontWeight: FontWeight.w700,
    color: color,
    letterSpacing: letterSpacing,
    height: 1.2,
  );

  static TextStyle price(
    double size, {
    Color color = AppColors.ink,
    FontWeight weight = FontWeight.w700,
  }) => TextStyle(
    fontSize: size,
    fontWeight: weight,
    color: color,
    letterSpacing: -0.2,
    height: 1.15,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

/// Centralized motion curves and durations for cohesive 60fps luxury feel.
abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration standard = Duration(milliseconds: 320);
  static const Duration slow = Duration(milliseconds: 560);
  static const Duration luxury = Duration(milliseconds: 780);
  static const Curve glide = Cubic(0.22, 1, 0.36, 1);
  static const Curve settle = Curves.easeOutCubic;
  static const Curve spring = Curves.easeOutBack;
}

/// Shared shadow presets.
abstract final class AppShadows {
  static const List<BoxShadow> soft = [
    BoxShadow(
      color: Color(0x0D1B1813),
      blurRadius: 20,
      offset: Offset(0, 8),
    ),
  ];

  static const List<BoxShadow> lifted = [
    BoxShadow(
      color: Color(0x1F0E0D0B),
      blurRadius: 32,
      offset: Offset(0, 14),
    ),
  ];

  static const List<BoxShadow> goldGlow = [
    BoxShadow(
      color: Color(0x38C9A24B),
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
  ];
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.gold,
    brightness: Brightness.light,
    primary: AppColors.goldDeep,
    onPrimary: AppColors.inkOnDark,
    secondary: AppColors.obsidian,
    surface: AppColors.ivory,
    onSurface: AppColors.ink,
    error: AppColors.ruby,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.ivory,
    splashColor: AppColors.gold.withValues(alpha: 0.12),
    highlightColor: Colors.transparent,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.ivory,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      titleTextStyle: AppText.display(21, color: AppColors.ink),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.ivory,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    dividerColor: AppColors.sandBorder,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.sandBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.sandBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.gold, width: 1.4),
      ),
      hintStyle: AppText.body(14, color: AppColors.inkSubtle),
    ),
  );
}
