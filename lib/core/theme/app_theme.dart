import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// نظام التصميم الجديد (Thimmah Redesign) — كل قيمة هون مأخوذة حرفياً
/// من ملف التصميم الكامل (61 شاشة، يشمل الوضع الداكن رسمياً الآن).
/// الألوان دافئة (warm ink/paper/brass) بدل الأزرق الملاحي القديم،
/// بلا رمادي بارد بأي ظل — حتى بالوضع الداكن.
class AppTheme {
  // ── الألوان (Light) ──────────────────────────────────────────────
  static const ink = Color(0xFF1E1B17);
  static const inkText = Color(0xFF23201B);
  static const paper = Color(0xFFF6F3EC);
  static const brass = Color(0xFF9A6A20);
  static const brassLink = Color(0xFF8A5D1A);
  static const whiteSurface = Color(0xFFFFFDF9);
  static const textSecondary = Color(0xFF4A443C);
  static const textMuted = Color(0xFF6E675E);
  static const borderDefault = Color(0xFFE6E1D7);
  static const borderPill = Color(0xFFDDD6C9);
  static const divider = Color(0xFFD8D2C4);
  static const dividerLight = Color(0xFFEFEBE2);

  static const positive = Color(0xFF2F6B46);
  static const positiveBg = Color(0xFFE4EFE7);
  static const negative = Color(0xFFA33A2A);
  static const negativeBg = Color(0xFFF7E6E1);
  static const neutral = Color(0xFF3A5878);
  static const neutralBg = Color(0xFFE5EBF2);

  static const proBorder = Color(0xFFE2CFA8);
  static const proBg = Color(0xFFFBF6EC);
  static const dangerBorder = Color(0xFFE8C4BA);
  static const dangerBg = Color(0xFFFBEFEB);
  static const dangerTextSubtle = Color(0xFF8A4436);

  static const healthBadgeGreen = Color(0xFF7DBF9A);
  static const darkCardSalmon = Color(0xFFE39A8B);
  static const darkCardMuted = Color(0xFF9A8F7C);
  static const darkCardMutedLight = Color(0xFFC9C2B4);
  static const darkCardHairline = Color(0xFF3A342C);
  static const dashedPillBorder = Color(0xFFC9A96A);
  static const toggleOffTrack = Color(0xFFD6CFC1);
  static const sheetHandle = Color(0xFFD0C9BB);

  /// أيقونة غير نشطة بالتنقّل السفلي (وضع فاتح).
  static const iconInactive = Color(0xFF9A9285);

  /// لون القيمة المموّهة (privacy mode / "لسه صفر" بأول تشغيل) —
  /// أدفأ من الرمادي العادي، ما يقرأ كخطأ أو تحذير.
  static const mutedFigure = Color(0xFF6E6559);
  static const mutedFigureOnLight = Color(0xFFC0B8A9);

  // ── الألوان (Dark) — من ملف التصميم الكامل، مو مشتقة تقديرياً ──────
  static const darkScreenBg = Color(0xFF14120E);
  static const darkCardBg = Color(0xFF1E1B17);
  static const darkCardBorder = Color(0xFF332D24);
  static const darkTextPrimary = Color(0xFFF0EBE0);
  static const darkTextSecondary = Color(0xFFA69C8C);
  static const darkIconInactive = Color(0xFF7A7061);
  static const darkBrass = Color(0xFFC9A96A);
  static const darkPositive = Color(0xFF7DBF9A);
  static const darkPositiveBg = Color(0xFF22392E);
  static const darkNegative = Color(0xFFE39A8B);
  static const darkNegativeBg = Color(0xFF3B241F);
  static const darkNeutral = Color(0xFF8FAAC8);
  static const darkProBorder = Color(0xFF4A3C22);
  static const darkProBg = Color(0xFF26200F);

  // ── توافق رجعي (أسماء قديمة لسه مستعملة بأماكن ما اتلمست بعد) ────
  static const navy = ink;
  static const blue = neutral;
  static const mint = positive;
  static const coral = negative;
  static const violet = brassLink;

  // ── نصف قطر الزوايا ───────────────────────────────────────────────
  static const radiusInput = 12.0;
  static const radiusButton = 14.0;
  static const radiusCard = 16.0;
  static const radiusCardLarge = 18.0;
  static const radiusHero = 24.0;
  static const radiusModal = 26.0;
  static const radiusPill = 99.0;

  // ── ظلال (أساس بنّي دافئ موحّد — بلا رمادي بارد) ───────────────────
  static const cardShadow = [
    BoxShadow(color: Color(0x0F281F14), blurRadius: 2, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x52281F14), blurRadius: 44, offset: Offset(0, 20), spreadRadius: -20),
  ];
  static const fabShadow = [
    BoxShadow(color: Color(0x73281F14), blurRadius: 22, offset: Offset(0, 10), spreadRadius: -8),
  ];
  static const cardShadowDark = [
    BoxShadow(color: Color(0x0F281F14), blurRadius: 2, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x73281F14), blurRadius: 44, offset: Offset(0, 20), spreadRadius: -20),
  ];
  static const fabShadowDark = [
    BoxShadow(color: Color(0x99000000), blurRadius: 22, offset: Offset(0, 10), spreadRadius: -8),
  ];

  // ── سلّم الخطوط (6 درجات) ─────────────────────────────────────────
  static TextStyle get figureStyle => GoogleFonts.ibmPlexSansArabic(fontSize: 44, fontWeight: FontWeight.w600, letterSpacing: -1.32, fontFeatures: const [FontFeature.tabularFigures()]);
  static TextStyle get titleStyle => GoogleFonts.ibmPlexSansArabic(fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -0.56);
  static TextStyle get sectionStyle => GoogleFonts.ibmPlexSansArabic(fontSize: 17, fontWeight: FontWeight.w600);
  static TextStyle get bodyStyle => GoogleFonts.ibmPlexSansArabic(fontSize: 15, fontWeight: FontWeight.w400);
  static TextStyle get labelStyle => GoogleFonts.ibmPlexSansArabic(fontSize: 13, fontWeight: FontWeight.w500, color: textMuted);
  static TextStyle get eyebrowStyle => GoogleFonts.ibmPlexMono(fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 1.76);

  /// عنوان القسم الفرعي بالإنجليزي يستعمل IBM Plex Mono متباعد الأحرف
  /// وأحرف كبيرة — العربي بلا حالة أحرف فما بيطبَّق هالتنسيق عليه أصلاً.
  /// استعمل هاد بدل [eyebrowStyle] بس بالسياقات اللي بتترجم فعلياً.
  static TextStyle get eyebrowMonoStyle => GoogleFonts.ibmPlexMono(fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 1.76);

  static ThemeData get light => _theme(Brightness.light);
  static ThemeData get dark => _theme(Brightness.dark);

  // ── ألوان دلالية تتبدّل حسب السطوع — استعملها بدل الثابت المباشر بأي
  // مكان ممكن يُعرض بالوضع الداكن، حتى تطابق الأزواج المعتمدة بالتصميم
  // (مثلاً أخضر فاتح #2F6B46 يصير #7DBF9A بالداكن، مو نفس اللون بشفافية أقل).
  static Color positiveOn(Brightness b) => b == Brightness.dark ? darkPositive : positive;
  static Color positiveBgOn(Brightness b) => b == Brightness.dark ? darkPositiveBg : positiveBg;
  static Color negativeOn(Brightness b) => b == Brightness.dark ? darkNegative : negative;
  static Color negativeBgOn(Brightness b) => b == Brightness.dark ? darkNegativeBg : negativeBg;
  static Color neutralOn(Brightness b) => b == Brightness.dark ? darkNeutral : neutral;
  static Color brassOn(Brightness b) => b == Brightness.dark ? darkBrass : brass;
  static Color cardBorderOn(Brightness b) => b == Brightness.dark ? darkCardBorder : borderDefault;
  static Color cardBgOn(Brightness b) => b == Brightness.dark ? darkCardBg : whiteSurface;
  static Color textMutedOn(Brightness b) => b == Brightness.dark ? darkTextSecondary : textMuted;
  static Color textPrimaryOn(Brightness b) => b == Brightness.dark ? darkTextPrimary : inkText;
  static List<BoxShadow> cardShadowOn(Brightness b) => b == Brightness.dark ? cardShadowDark : cardShadow;

  /// خلفية/حدّ رقاقة "Pro" — نفس زوج `darkProBg`/`darkProBorder` المعتمد
  /// أصلاً بالتصميم (مستعمل يدوياً بـ`account_type_screen.dart`)، صار
  /// هلق دالة موحّدة بدل تكرار `brightness == Brightness.dark ? ... : ...`
  /// بكل موقع استعمال.
  static Color proBgOn(Brightness b) => b == Brightness.dark ? darkProBg : proBg;
  static Color proBorderOn(Brightness b) => b == Brightness.dark ? darkProBorder : proBorder;

  /// لا يوجد زوج داكن مخصّص لـ"خطر" أو "محايد" بملف التصميم — نشتق
  /// خلفية/حدّ بالوضع الداكن من لون الحالة الدلالية نفسه (`negativeOn`/
  /// `neutralOn`) بشفافية منخفضة، بدل اختلاق لون جديد. نفس أسلوب
  /// الشفافية المستعمل أصلاً بعدة شاشات (مثلاً `brassOn(...).withValues(alpha: .12)`).
  static Color dangerBgOn(Brightness b) => b == Brightness.dark ? negativeOn(b).withValues(alpha: 0.16) : dangerBg;
  static Color dangerBorderOn(Brightness b) => b == Brightness.dark ? negativeOn(b).withValues(alpha: 0.4) : dangerBorder;
  static Color neutralBgOn(Brightness b) => b == Brightness.dark ? neutralOn(b).withValues(alpha: 0.16) : neutralBg;

  /// خلفية الشاشة نفسها — نفس القيمة اللي بيستعملها `Scaffold` تلقائياً
  /// (`scaffoldBackgroundColor` بـ`_theme` تحت)، بس متاحة كدالة مباشرة
  /// لأي `Scaffold` بيحدد `backgroundColor` صراحة بدل ما يعتمد على
  /// الثيم. استعملها دايماً بدل `AppTheme.paper` الثابتة لأي شاشة ممكن
  /// تُعرض بالوضع الداكن — التثبيت على `paper` هو بالضبط السبب اللي
  /// بيخلّي بطاقات داكنة (عبر `cardBgOn`/`heroSurfaceOn`) تطفو فوق
  /// خلفية فاتحة وتصير غير مقروءة.
  static Color screenBgOn(Brightness b) => b == Brightness.dark ? darkScreenBg : paper;

  /// "سطح البطل" (hero/summary card) بينعكس بالوضع الداكن: يصبح ورقياً
  /// فاتحاً على أرضية داكنة، بدل الحبر الغامق المعتاد بالوضع الفاتح.
  /// نفس القاعدة الموحّدة بكل شاشة فيها بطاقة رئيسية (الرئيسية، المؤشرات،
  /// تفاصيل الشخص، الخطط، التوقّعات، التقرير الشهري).
  static Color heroSurfaceOn(Brightness b) => b == Brightness.dark ? paper : ink;
  static Color heroOnSurfaceOn(Brightness b) => b == Brightness.dark ? inkText : whiteSurface;
  static Color heroMutedOn(Brightness b) => b == Brightness.dark ? textMuted : darkCardMutedLight;

  static ThemeData _theme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final surface = isDark ? darkScreenBg : paper;
    final surfaceContainer = isDark ? darkCardBg : whiteSurface;
    final onSurface = isDark ? darkTextPrimary : inkText;
    final onSurfaceMuted = isDark ? darkTextSecondary : textMuted;
    final border = isDark ? darkCardBorder : borderDefault;
    final accent = isDark ? darkBrass : brass;

    final scheme = ColorScheme.fromSeed(
      seedColor: brass,
      brightness: brightness,
      primary: accent,
      onPrimary: isDark ? ink : whiteSurface,
      surface: surface,
      onSurface: onSurface,
      error: isDark ? darkNegative : negative,
    );

    final baseTextTheme = _plexTextTheme(isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme).apply(bodyColor: onSurface, displayColor: onSurface);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: surface,
      fontFamily: GoogleFonts.ibmPlexSansArabic().fontFamily,
      textTheme: baseTextTheme,
      dividerColor: border,
      appBarTheme: AppBarTheme(centerTitle: false, elevation: 0, backgroundColor: surface, surfaceTintColor: Colors.transparent, foregroundColor: onSurface),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceContainer,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(radiusInput), borderSide: BorderSide(color: border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(radiusInput), borderSide: BorderSide(color: border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(radiusInput), borderSide: BorderSide(color: accent, width: 1.5)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: labelStyle.copyWith(color: onSurfaceMuted),
      ),
      cardTheme: CardThemeData(
        color: surfaceContainer,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusCard), side: BorderSide(color: border)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: isDark ? paper : ink,
          foregroundColor: isDark ? ink : whiteSurface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusButton)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: bodyStyle.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: onSurface,
          side: BorderSide(color: border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusButton)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: isDark ? darkBrass : brassLink)),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surfaceContainer,
        indicatorColor: isDark ? accent.withValues(alpha: 0.24) : const Color(0xFFF1E7D3),
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) => labelStyle.copyWith(fontSize: 11, color: states.contains(WidgetState.selected) ? onSurface : (isDark ? darkIconInactive : iconInactive))),
        iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(color: states.contains(WidgetState.selected) ? onSurface : (isDark ? darkIconInactive : iconInactive))),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(backgroundColor: accent, foregroundColor: isDark ? ink : whiteSurface, shape: const StadiumBorder()),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      ),
      dialogTheme: DialogThemeData(backgroundColor: surface, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusModal))),
    );
  }
}

/// نفس `GoogleFonts.ibmPlexSansArabicTextTheme` بس على `TextTheme` تبع
/// `material_ui` — google_fonts لسا مبني على `package:flutter/material.dart`
/// ونوع TextTheme تبعه مختلف. `TextStyle` نفسه مشترك، فمنحوّل كل نمط لحاله.
TextTheme _plexTextTheme(TextTheme base) {
  TextStyle? plex(TextStyle? style) => style == null ? null : GoogleFonts.ibmPlexSansArabic(textStyle: style);
  return base.copyWith(
    displayLarge: plex(base.displayLarge),
    displayMedium: plex(base.displayMedium),
    displaySmall: plex(base.displaySmall),
    headlineLarge: plex(base.headlineLarge),
    headlineMedium: plex(base.headlineMedium),
    headlineSmall: plex(base.headlineSmall),
    titleLarge: plex(base.titleLarge),
    titleMedium: plex(base.titleMedium),
    titleSmall: plex(base.titleSmall),
    bodyLarge: plex(base.bodyLarge),
    bodyMedium: plex(base.bodyMedium),
    bodySmall: plex(base.bodySmall),
    labelLarge: plex(base.labelLarge),
    labelMedium: plex(base.labelMedium),
    labelSmall: plex(base.labelSmall),
  );
}
