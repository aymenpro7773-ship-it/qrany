import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum AppThemeId {
  meccanGold,
  nabawiEmerald,
  calmNight,
  classicMushaf,
  royalAndalusian,
}

class AppThemePreset {
  final AppThemeId id;
  final String nameAr;
  final String subtitleAr;
  final Brightness brightness;
  final Color primary;
  final Color secondary;
  final Color background;
  final Color surface;
  final Color card;
  final Color textPrimary;
  final Color textSecondary;
  final Color goldAccent;
  final Color highlight;

  const AppThemePreset({
    required this.id,
    required this.nameAr,
    required this.subtitleAr,
    required this.brightness,
    required this.primary,
    required this.secondary,
    required this.background,
    required this.surface,
    required this.card,
    required this.textPrimary,
    required this.textSecondary,
    required this.goldAccent,
    required this.highlight,
  });
}

class ArabicFontOption {
  final String id;
  final String nameAr;
  final String descriptionAr;
  final String googleFontName;

  const ArabicFontOption({
    required this.id,
    required this.nameAr,
    required this.descriptionAr,
    required this.googleFontName,
  });
}

class AppThemes {
  static const List<AppThemePreset> presets = [
    AppThemePreset(
      id: AppThemeId.nabawiEmerald,
      nameAr: 'الزمردي النبوي',
      subtitleAr: 'مظهر نهاري هادئ باللون الأخضر الزمردي والذهبي',
      brightness: Brightness.light,
      primary: Color(0xFF0F5E4D),
      secondary: Color(0xFFC89B3C),
      background: Color(0xFFF6F7F2),
      surface: Color(0xFFFFFFFF),
      card: Color(0xFFFFFFFF),
      textPrimary: Color(0xFF162722),
      textSecondary: Color(0xFF5A6D66),
      goldAccent: Color(0xFFC89B3C),
      highlight: Color(0xFFE3F2EC),
    ),
    AppThemePreset(
      id: AppThemeId.meccanGold,
      nameAr: 'المكي الذهبي',
      subtitleAr: 'فخامة الأسود الملكي مع الذهبي المكي الدافئ',
      brightness: Brightness.light,
      primary: Color(0xFF2B241D),
      secondary: Color(0xFFD4A438),
      background: Color(0xFFFAF6EE),
      surface: Color(0xFFFFFFFF),
      card: Color(0xFFFFFDF8),
      textPrimary: Color(0xFF1F1A14),
      textSecondary: Color(0xFF6B5E4E),
      goldAccent: Color(0xFFD4A438),
      highlight: Color(0xFFF5EBD2),
    ),
    AppThemePreset(
      id: AppThemeId.calmNight,
      nameAr: 'الليل الهادئ',
      subtitleAr: 'وضع ليلي مريح للعين لقراءة الورد والتهجد',
      brightness: Brightness.dark,
      primary: Color(0xFF2DD4A7),
      secondary: Color(0xFFE3B857),
      background: Color(0xFF0D1418),
      surface: Color(0xFF152026),
      card: Color(0xFF1B2930),
      textPrimary: Color(0xFFF1F5F3),
      textSecondary: Color(0xFF9CB0AA),
      goldAccent: Color(0xFFE3B857),
      highlight: Color(0xFF1F3835),
    ),
    AppThemePreset(
      id: AppThemeId.classicMushaf,
      nameAr: 'المصحف العثماني',
      subtitleAr: 'ورق كريمي دافئ يحاكي صفحات المصحف الورقي',
      brightness: Brightness.light,
      primary: Color(0xFF6D4226),
      secondary: Color(0xFFB37A3C),
      background: Color(0xFFF4EAD5),
      surface: Color(0xFFFAF3E3),
      card: Color(0xFFFDF8EC),
      textPrimary: Color(0xFF2C1B10),
      textSecondary: Color(0xFF705642),
      goldAccent: Color(0xFFB37A3C),
      highlight: Color(0xFFEBDCB9),
    ),
    AppThemePreset(
      id: AppThemeId.royalAndalusian,
      nameAr: 'الأندلسي الليلي',
      subtitleAr: 'أزرق نيلي عميق بزخارف ذهبية هادئة',
      brightness: Brightness.dark,
      primary: Color(0xFF68A4FF),
      secondary: Color(0xFFE0B454),
      background: Color(0xFF101326),
      surface: Color(0xFF191F3A),
      card: Color(0xFF202747),
      textPrimary: Color(0xFFF4F6FF),
      textSecondary: Color(0xFFA7B0D6),
      goldAccent: Color(0xFFE0B454),
      highlight: Color(0xFF2A345E),
    ),
  ];

  static const List<ArabicFontOption> fonts = [
    ArabicFontOption(
      id: 'amiri',
      nameAr: 'خط أميري (نسخ أصيل)',
      descriptionAr: 'مثالي للقرآن والحديث والنصوص التراثية',
      googleFontName: 'Amiri',
    ),
    ArabicFontOption(
      id: 'scheherazade',
      nameAr: 'خط شهرزاد المصحفي',
      descriptionAr: 'قريب جداً من الرسم العثماني الواضح',
      googleFontName: 'Scheherazade New',
    ),
    ArabicFontOption(
      id: 'naskh',
      nameAr: 'نوتو نسخ العربي',
      descriptionAr: 'وضوح عالٍ وتوازن ممتاز للقراءة الطويلة',
      googleFontName: 'Noto Naskh Arabic',
    ),
    ArabicFontOption(
      id: 'cairo',
      nameAr: 'خط القاهرة العصري',
      descriptionAr: 'مظهر حديث أنيق للواجهات والقوائم',
      googleFontName: 'Cairo',
    ),
    ArabicFontOption(
      id: 'tajawal',
      nameAr: 'خط تجوال الناعم',
      descriptionAr: 'خفيف ومريح للعين في البطاقات والقصص',
      googleFontName: 'Tajawal',
    ),
  ];

  static AppThemePreset byId(AppThemeId id) {
    return presets.firstWhere(
      (p) => p.id == id,
      orElse: () => presets.first,
    );
  }

  static ArabicFontOption fontById(String id) {
    return fonts.firstWhere(
      (f) => f.id == id,
      orElse: () => fonts.first,
    );
  }

  static TextStyle buildTextStyle({
    required String fontId,
    double fontSize = 16,
    FontWeight fontWeight = FontWeight.normal,
    Color? color,
    double? height,
  }) {
    final option = fontById(fontId);
    final base = TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
    try {
      return GoogleFonts.getFont(option.googleFontName, textStyle: base);
    } catch (_) {
      return base;
    }
  }

  static TextStyle quranTextStyle({
    required String quranFontId,
    double fontSize = 24,
    Color? color,
    double height = 2.0,
  }) {
    return buildTextStyle(
      fontId: quranFontId,
      fontSize: fontSize,
      fontWeight: FontWeight.w500,
      color: color,
      height: height,
    );
  }

  static ThemeData toMaterialTheme(AppThemePreset preset, String uiFontId) {
    final isDark = preset.brightness == Brightness.dark;
    final colorScheme = ColorScheme(
      brightness: preset.brightness,
      primary: preset.primary,
      onPrimary: isDark ? Colors.black : Colors.white,
      secondary: preset.secondary,
      onSecondary: Colors.black,
      error: const Color(0xFFD94A4A),
      onError: Colors.white,
      surface: preset.surface,
      onSurface: preset.textPrimary,
    );

    TextTheme baseTextTheme = isDark
        ? ThemeData.dark().textTheme
        : ThemeData.light().textTheme;

    try {
      final fontName = fontById(uiFontId).googleFontName;
      baseTextTheme = GoogleFonts.getTextTheme(fontName, baseTextTheme);
    } catch (_) {}

    return ThemeData(
      useMaterial3: true,
      brightness: preset.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: preset.background,
      textTheme: baseTextTheme.apply(
        bodyColor: preset.textPrimary,
        displayColor: preset.textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: preset.surface,
        foregroundColor: preset.textPrimary,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: preset.card,
        elevation: 1.5,
        shadowColor: Colors.black.withAlpha(25),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: preset.primary.withAlpha(28),
            width: 1,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: preset.highlight,
        labelStyle: TextStyle(color: preset.textPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
