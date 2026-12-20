import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum AppThemeId {
  nabawiEmerald,
  meccanGold,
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
  final String fontName;
  final bool isLocalAsset;

  const ArabicFontOption({
    required this.id,
    required this.nameAr,
    required this.descriptionAr,
    required this.fontName,
    this.isLocalAsset = false,
  });
}

class AppThemes {
  static const List<AppThemePreset> presets = [
    AppThemePreset(
      id: AppThemeId.nabawiEmerald,
      nameAr: 'الزمردي النبوي',
      subtitleAr: 'أخضر زمردي ملكي مع ذهبي دافئ',
      brightness: Brightness.light,
      primary: Color(0xFF0C5B4A),
      secondary: Color(0xFFC59636),
      background: Color(0xFFF4F6F0),
      surface: Color(0xFFFFFFFF),
      card: Color(0xFFFFFFFF),
      textPrimary: Color(0xFF13241F),
      textSecondary: Color(0xFF536962),
      goldAccent: Color(0xFFC59636),
      highlight: Color(0xFFE1F1EB),
    ),
    AppThemePreset(
      id: AppThemeId.classicMushaf,
      nameAr: 'المصحف العثماني',
      subtitleAr: 'ورق كريمي دافئ مريح للعين كالمصحف الورقي',
      brightness: Brightness.light,
      primary: Color(0xFF6B3E23),
      secondary: Color(0xFFB57B3C),
      background: Color(0xFFF4E9D2),
      surface: Color(0xFFFAF2E0),
      card: Color(0xFFFDF8EA),
      textPrimary: Color(0xFF2B1A0F),
      textSecondary: Color(0xFF6E5340),
      goldAccent: Color(0xFFB57B3C),
      highlight: Color(0xFFEBDAB6),
    ),
    AppThemePreset(
      id: AppThemeId.meccanGold,
      nameAr: 'المكي الذهبي',
      subtitleAr: 'وقار داكن مع الذهبي المكي',
      brightness: Brightness.light,
      primary: Color(0xFF2D231B),
      secondary: Color(0xFFD4A438),
      background: Color(0xFFFAF6EC),
      surface: Color(0xFFFFFFFF),
      card: Color(0xFFFFFCF5),
      textPrimary: Color(0xFF1E1812),
      textSecondary: Color(0xFF6A5C4D),
      goldAccent: Color(0xFFD4A438),
      highlight: Color(0xFFF3E7CB),
    ),
    AppThemePreset(
      id: AppThemeId.calmNight,
      nameAr: 'ليل التهجد',
      subtitleAr: 'وضع ليلي عميق مريح للقراءة الطويلة',
      brightness: Brightness.dark,
      primary: Color(0xFF2AD1A3),
      secondary: Color(0xFFE4B95A),
      background: Color(0xFF0B1216),
      surface: Color(0xFF131E24),
      card: Color(0xFF19272E),
      textPrimary: Color(0xFFF0F5F3),
      textSecondary: Color(0xFF9BB0AA),
      goldAccent: Color(0xFFE4B95A),
      highlight: Color(0xFF1C3532),
    ),
    AppThemePreset(
      id: AppThemeId.royalAndalusian,
      nameAr: 'الأندلسي الليلي',
      subtitleAr: 'أزرق ليلي فاخر بزخارف ذهبية',
      brightness: Brightness.dark,
      primary: Color(0xFF6CA6FF),
      secondary: Color(0xFFE2B656),
      background: Color(0xFF0E1224),
      surface: Color(0xFF171D38),
      card: Color(0xFF1F2647),
      textPrimary: Color(0xFFF3F6FF),
      textSecondary: Color(0xFFA5AED4),
      goldAccent: Color(0xFFE2B656),
      highlight: Color(0xFF28325C),
    ),
  ];

  static const List<ArabicFontOption> fonts = [
    ArabicFontOption(
      id: 'uthmani',
      nameAr: 'الخط العثماني (حفص الرسمي)',
      descriptionAr: 'خط مصحف المدينة المدمج بدون إنترنت',
      fontName: 'UthmanicHafs',
      isLocalAsset: true,
    ),
    ArabicFontOption(
      id: 'amiri',
      nameAr: 'خط أميري الأصيل',
      descriptionAr: 'ممتاز للقرآن والتفسير والحديث',
      fontName: 'Amiri',
    ),
    ArabicFontOption(
      id: 'scheherazade',
      nameAr: 'خط شهرزاد المصحفي',
      descriptionAr: 'تشكيل واضح وتوازن مريح للعين',
      fontName: 'Scheherazade New',
    ),
    ArabicFontOption(
      id: 'naskh',
      nameAr: 'نوتو نسخ العربي',
      descriptionAr: 'مثالي لكتب التفسير والسيرة والقصص',
      fontName: 'Noto Naskh Arabic',
    ),
    ArabicFontOption(
      id: 'cairo',
      nameAr: 'خط القاهرة العصري',
      descriptionAr: 'أنيق وواضح للقوائم والواجهات',
      fontName: 'Cairo',
    ),
    ArabicFontOption(
      id: 'tajawal',
      nameAr: 'خط تجوال الناعم',
      descriptionAr: 'مريح وسلس في البطاقات والاختبارات',
      fontName: 'Tajawal',
    ),
  ];

  static AppThemePreset byId(AppThemeId id) =>
      presets.firstWhere((p) => p.id == id, orElse: () => presets.first);

  static ArabicFontOption fontById(String id) =>
      fonts.firstWhere((f) => f.id == id, orElse: () => fonts.first);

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
    if (option.isLocalAsset) {
      return base.copyWith(fontFamily: option.fontName);
    }
    try {
      return GoogleFonts.getFont(option.fontName, textStyle: base);
    } catch (_) {
      return base;
    }
  }

  static TextStyle quranTextStyle({
    required String quranFontId,
    double fontSize = 25,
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

    TextTheme baseTextTheme =
        isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme;
    final uiOption = fontById(uiFontId);
    if (!uiOption.isLocalAsset) {
      try {
        baseTextTheme =
            GoogleFonts.getTextTheme(uiOption.fontName, baseTextTheme);
      } catch (_) {}
    }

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
          side: BorderSide(color: preset.primary.withAlpha(30), width: 1),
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
