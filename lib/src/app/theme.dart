import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Apple Human Interface Guidelines (HIG) asosidagi ProHome ranglar tizimi.
class AppColors {
  AppColors._();

  // Apple uslubidagi yorqin, toza zumrad (Emerald/Teal) — asosiy brend rangi
  static const Color primary = Color(0xFF00B779);
  static const Color primaryHover = Color(0xFF00A26B);
  static const Color primaryDeep = Color(0xFF007A50);
  static const Color primaryBright = Color(0xFF10E29B);
  static const Color primaryLight = Color(0xFFE6F9F2);
  static const Color accent = Color(
    0xFFFF9500,
  ); // Apple iOS issiq apelsin (Orange)

  // iOS Light palette (Apple System Grouped)
  static const Color lightBg = Color(0xFFF2F2F7);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFE5E5EA);
  static const Color lightText = Color(0xFF000000);
  static const Color lightMuted = Color(0xFF8E8E93);
  static const Color lightBorder = Color(0xFFE5E5EA);

  // iOS Dark palette (Apple System Background Dark)
  static const Color darkBg = Color(0xFF000000);
  static const Color darkSurface = Color(0xFF1C1C1E);
  static const Color darkSurfaceAlt = Color(0xFF2C2C2E);
  static const Color darkText = Color(0xFFFFFFFF);
  static const Color darkMuted = Color(0xFF8E8E93);
  static const Color darkBorder = Color(0xFF38383A);

  // Semantik ranglar (Apple System Colors)
  static const Color danger = Color(0xFFFF3B30);
  static const Color success = Color(0xFF34C759);
  static const Color warning = Color(0xFFFFCC00);
  static const Color info = Color(0xFF007AFF);

  /// Apple uslubidagi nafis brend gradienti
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryBright, primary, primaryDeep],
  );
}

/// Apple Human Interface Guidelines (HIG) asosidagi ProHome spacing tizimi.
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
}

/// Apple iOS squircle radius tizimi.
class AppRadius {
  AppRadius._();

  static const double xs = 6;
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 18;
  static const double xl = 22;
  static const double pill = 999;

  static const BorderRadius roundedXs = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius roundedSm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius roundedMd = BorderRadius.all(Radius.circular(md));
  static const BorderRadius roundedLg = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius roundedXl = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius roundedPill = BorderRadius.all(
    Radius.circular(pill),
  );
}

/// Standart Apple-style typography ierarxiyasi.
class AppTextStyles {
  AppTextStyles._();

  static TextStyle largeTitle({Color? color}) => TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: 32,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.8,
    color: color,
  );

  static TextStyle title1({Color? color}) => TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: 26,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.6,
    color: color,
  );

  static TextStyle title2({Color? color}) => TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: 20,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.4,
    color: color,
  );

  static TextStyle title3({Color? color}) => TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: 17,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
    color: color,
  );

  static TextStyle headline({Color? color}) => TextStyle(
    fontFamily: 'Inter',
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
    color: color,
  );

  static TextStyle body({Color? color, double height = 1.35}) => TextStyle(
    fontFamily: 'Inter',
    fontSize: 15,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.2,
    height: height,
    color: color,
  );

  static TextStyle bodyMedium({Color? color, double height = 1.35}) =>
      TextStyle(
        fontFamily: 'Inter',
        fontSize: 15,
        fontWeight: FontWeight.w500,
        letterSpacing: -0.2,
        height: height,
        color: color,
      );

  static TextStyle subhead({Color? color}) => TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.2,
    color: color,
  );

  static TextStyle footnote({Color? color}) => TextStyle(
    fontFamily: 'Inter',
    fontSize: 13,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.1,
    color: color,
  );

  static TextStyle caption({Color? color}) => TextStyle(
    fontFamily: 'Inter',
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.1,
    color: color,
  );

  static TextStyle badge({Color? color}) => TextStyle(
    fontFamily: 'Inter',
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    color: color,
  );
}

class AppTheme {
  AppTheme._();

  /// Apple iOS squircle radiusi (Standart karta: 18, Hero: 22, Pill: 999)
  static const double radius = 18;

  /// TALAB: BoxShadow mutlaqo ishlatilmasin! Bo'sh ro'yxat qaytaradi.
  static List<BoxShadow> softShadow(Brightness b) => const <BoxShadow>[];

  static ThemeData light() => _base(
    brightness: Brightness.light,
    scheme: const ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      secondary: AppColors.accent,
      onSecondary: Colors.white,
      surface: AppColors.lightSurface,
      surfaceContainer: Color(0xFFF2F2F7),
      surfaceContainerHighest: Color(0xFFE5E5EA),
      surfaceContainerHigh: Color(0xFFEAEAEF),
      surfaceContainerLow: Color(0xFFF9F9FB),
      onSurface: AppColors.lightText,
      error: AppColors.danger,
      outlineVariant: AppColors.lightBorder,
    ),
    scaffoldBg: AppColors.lightBg,
    muted: AppColors.lightMuted,
    border: AppColors.lightBorder,
  );

  static ThemeData dark() => _base(
    brightness: Brightness.dark,
    scheme: const ColorScheme.dark(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      secondary: AppColors.accent,
      onSecondary: Colors.black,
      surface: AppColors.darkSurface,
      surfaceContainer: Color(0xFF2C2C2E),
      surfaceContainerHighest: Color(0xFF3A3A3C),
      surfaceContainerHigh: Color(0xFF323234),
      surfaceContainerLow: Color(0xFF141416),
      onSurface: AppColors.darkText,
      error: AppColors.danger,
      outlineVariant: AppColors.darkBorder,
    ),
    scaffoldBg: AppColors.darkBg,
    muted: AppColors.darkMuted,
    border: AppColors.darkBorder,
  );

  static ThemeData _base({
    required Brightness brightness,
    required ColorScheme scheme,
    required Color scaffoldBg,
    required Color muted,
    required Color border,
  }) {
    // Apple SF Pro shriftiga eng yaqin Inter shrifti, qat'iy Apple spacing bilan
    final textTheme =
        (brightness == Brightness.dark
                ? ThemeData.dark().textTheme
                : ThemeData.light().textTheme)
            .apply(
              fontFamily: 'Inter',
              bodyColor: scheme.onSurface,
              displayColor: scheme.onSurface,
            );

    return ThemeData(
      useMaterial3: true,
      // iOS xatti-harakati: orqaga shevron, iOS matn tanlash va scroll.
      platform: TargetPlatform.iOS,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
      splashColor: Colors.transparent,
      highlightColor: scheme.onSurface.withValues(alpha: 0.05),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      cupertinoOverrideTheme: CupertinoThemeData(
        brightness: brightness,
        primaryColor: AppColors.primary,
        scaffoldBackgroundColor: scaffoldBg,
        barBackgroundColor: scaffoldBg.withValues(alpha: 0.9),
        textTheme: CupertinoTextThemeData(
          primaryColor: scheme.onSurface,
          textStyle: TextStyle(color: scheme.onSurface, fontFamily: 'Inter'),
        ),
      ),
      textTheme: textTheme.copyWith(
        displayLarge: textTheme.displayLarge?.copyWith(
          letterSpacing: -0.8,
          fontWeight: FontWeight.w800,
        ),
        headlineMedium: textTheme.headlineMedium?.copyWith(
          fontFamily: 'PlusJakartaSans',
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
        headlineSmall: textTheme.headlineSmall?.copyWith(
          fontFamily: 'PlusJakartaSans',
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
        titleLarge: textTheme.titleLarge?.copyWith(
          fontFamily: 'PlusJakartaSans',
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        titleMedium: textTheme.titleMedium?.copyWith(
          fontFamily: 'PlusJakartaSans',
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
        titleSmall: textTheme.titleSmall?.copyWith(
          fontFamily: 'PlusJakartaSans',
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
        ),
        bodyLarge: textTheme.bodyLarge?.copyWith(
          letterSpacing: -0.3,
          height: 1.35,
        ),
        bodyMedium: textTheme.bodyMedium?.copyWith(
          letterSpacing: -0.2,
          height: 1.35,
        ),
        bodySmall: textTheme.bodySmall?.copyWith(
          letterSpacing: -0.1,
          height: 1.3,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true, // Apple iOS markaziy sarlavha uslubi
        iconTheme: IconThemeData(color: scheme.onSurface, size: 20),
        titleTextStyle: TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(
            color: border.withValues(
              alpha: brightness == Brightness.dark ? 0.35 : 0.65,
            ),
            width: 0.5,
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: border.withValues(alpha: 0.5),
        thickness: 0.5,
        space: 1,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: brightness == Brightness.dark
            ? const Color(0xFF1C1C1E)
            : Colors.white,
        side: BorderSide(
          color: border.withValues(
            alpha: brightness == Brightness.dark ? 0.4 : 0.6,
          ),
          width: 0.5,
        ),
        labelStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          letterSpacing: -0.2,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: brightness == Brightness.dark
            ? AppColors.darkSurfaceAlt
            : const Color(0xFFE9E9EE),
        hintStyle: TextStyle(color: muted, fontSize: 15, letterSpacing: -0.2),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          minimumSize: const Size.fromHeight(50),
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.3,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          minimumSize: const Size.fromHeight(50),
          side: BorderSide(color: border, width: 0.8),
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.3,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: brightness == Brightness.dark
            ? const Color(0xFF2C2C2E)
            : const Color(0xFF1C1C1E),
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          letterSpacing: -0.2,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      extensions: [AppSemanticColors(muted: muted, border: border)],
    );
  }
}

/// `Theme.of(context).extension<AppSemanticColors>()!` orqali olinadi.
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({required this.muted, required this.border});
  final Color muted;
  final Color border;

  @override
  AppSemanticColors copyWith({Color? muted, Color? border}) =>
      AppSemanticColors(
        muted: muted ?? this.muted,
        border: border ?? this.border,
      );

  @override
  AppSemanticColors lerp(AppSemanticColors? other, double t) {
    if (other == null) return this;
    return AppSemanticColors(
      muted: Color.lerp(muted, other.muted, t)!,
      border: Color.lerp(border, other.border, t)!,
    );
  }
}

extension ThemeX on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get texts => Theme.of(this).textTheme;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get muted =>
      Theme.of(this).extension<AppSemanticColors>()?.muted ?? Colors.grey;
  Color get border =>
      Theme.of(this).extension<AppSemanticColors>()?.border ??
      Colors.grey.shade300;
  List<BoxShadow> get softShadow =>
      AppTheme.softShadow(Theme.of(this).brightness);

  /// Apple HIG bo‘yicha pastki panel va tugmalar uchun xavfsiz masofa.
  /// Android/iOS navigatsiya paneli (gesture pill / 3-button) ustidan
  /// tugmalar juda pastga tushib ketmasligini kafolatlaydi.
  double get bottomBarPadding {
    final bottom = MediaQuery.of(this).viewPadding.bottom;
    return bottom > 0 ? bottom + 12 : 24.0;
  }

  /// Oq/och fonda matn sifatida ishlatish uchun — `AppColors.primary`
  /// (#00B779) oq fonda WCAG AA'dan o'tmaydi (~2.6:1, kerak 4.5:1).
  /// `primaryDeep` esa 5.4:1 bilan o'tadi. Qorong'i rejimda esa aksincha —
  /// `primary`ning o'zi qora fonda allaqachon 8:1 beradi, `primaryDeep`
  /// esa tushib ketadi (3.9:1) — shu sabab rejimga qarab tanlanadi.
  /// Faqat ochiq fondagi MATN uchun (tugma foni, ikonka yoki alpha-blend
  /// qilingan nishon fonlari uchun emas).
  Color get primaryText => isDark ? AppColors.primary : AppColors.primaryDeep;
}
