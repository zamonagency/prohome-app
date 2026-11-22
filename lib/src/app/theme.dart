import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

abstract final class AppFontSize {
  static const double micro = 10;
  static const double caption2 = 11;
  static const double caption = 12;
  static const double footnote = 13;
  static const double subhead = 14;
  static const double body = 15;
  static const double callout = 16;
  static const double headline = 17;
  static const double title3 = 18;
  static const double title2 = 20;
  static const double title1 = 22;
  static const double large = 26;
  static const double display = 32;
  static const double hero = 34;
}

class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF00B779);
  static const Color primaryHover = Color(0xFF00A26B);
  static const Color primaryDeep = Color(0xFF007A50);
  static const Color primaryBright = Color(0xFF10E29B);
  static const Color primaryLight = Color(0xFFE6F9F2);
  static const Color accent = Color(0xFFFF9500);

  static const Color lightBg = Color(0xFFF2F2F7);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFE5E5EA);
  static const Color lightText = Color(0xFF000000);
  static const Color lightMuted = Color(0xFF8E8E93);
  static const Color lightBorder = Color(0xFFE5E5EA);

  static const Color darkBg = Color(0xFF000000);
  static const Color darkSurface = Color(0xFF1C1C1E);
  static const Color darkSurfaceAlt = Color(0xFF2C2C2E);
  static const Color darkText = Color(0xFFFFFFFF);
  static const Color darkMuted = Color(0xFF8E8E93);
  static const Color darkBorder = Color(0xFF38383A);

  static const Color danger = Color(0xFFFF3B30);
  static const Color success = Color(0xFF34C759);
  static const Color warning = Color(0xFFFFCC00);
  static const Color info = Color(0xFF007AFF);
  static const Color indigo = Color(0xFF5856D6);
  static const Color amber = Color(0xFFFFB300);
  static const Color teal = Color(0xFF30B0C7);
  static const Color telegram = Color(0xFF2AABEE);

  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryBright, primary, primaryDeep],
  );
}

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

class AppTextStyles {
  AppTextStyles._();

  static TextStyle largeTitle({Color? color}) => TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: AppFontSize.display,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.8,
    color: color,
  );

  static TextStyle title1({Color? color}) => TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: AppFontSize.large,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.6,
    color: color,
  );

  static TextStyle title2({Color? color}) => TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: AppFontSize.title2,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.4,
    color: color,
  );

  static TextStyle title3({Color? color}) => TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: AppFontSize.headline,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
    color: color,
  );

  static TextStyle headline({Color? color}) => TextStyle(
    fontFamily: 'Inter',
    fontSize: AppFontSize.callout,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
    color: color,
  );

  static TextStyle body({Color? color, double height = 1.35}) => TextStyle(
    fontFamily: 'Inter',
    fontSize: AppFontSize.body,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.2,
    height: height,
    color: color,
  );

  static TextStyle bodyMedium({Color? color, double height = 1.35}) =>
      TextStyle(
        fontFamily: 'Inter',
        fontSize: AppFontSize.body,
        fontWeight: FontWeight.w500,
        letterSpacing: -0.2,
        height: height,
        color: color,
      );

  static TextStyle subhead({Color? color}) => TextStyle(
    fontFamily: 'Inter',
    fontSize: AppFontSize.subhead,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.2,
    color: color,
  );

  static TextStyle footnote({Color? color}) => TextStyle(
    fontFamily: 'Inter',
    fontSize: AppFontSize.footnote,
    fontWeight: FontWeight.w400,
    letterSpacing: -0.1,
    color: color,
  );

  static TextStyle caption({Color? color}) => TextStyle(
    fontFamily: 'Inter',
    fontSize: AppFontSize.caption,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.1,
    color: color,
  );

  static TextStyle badge({Color? color}) => TextStyle(
    fontFamily: 'Inter',
    fontSize: AppFontSize.caption2,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    color: color,
  );
}

class AppTheme {
  AppTheme._();

  static const double radius = 18;

  static List<BoxShadow> softShadow(Brightness b) => const <BoxShadow>[];

  static ThemeData light() => _base(
    brightness: Brightness.light,
    scheme: const ColorScheme.light(
      primary: AppColors.primary,
      secondary: AppColors.accent,
      onSecondary: Colors.white,
      surfaceContainer: Color(0xFFF2F2F7),
      surfaceContainerHighest: Color(0xFFE5E5EA),
      surfaceContainerHigh: Color(0xFFEAEAEF),
      surfaceContainerLow: Color(0xFFF9F9FB),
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
      surface: AppColors.darkSurface,
      surfaceContainer: Color(0xFF2C2C2E),
      surfaceContainerHighest: Color(0xFF3A3A3C),
      surfaceContainerHigh: Color(0xFF323234),
      surfaceContainerLow: Color(0xFF141416),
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
        centerTitle: true,
        iconTheme: IconThemeData(color: scheme.onSurface, size: 20),
        titleTextStyle: TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: AppFontSize.headline,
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
          fontSize: AppFontSize.caption,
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
        hintStyle: TextStyle(
          color: muted,
          fontSize: AppFontSize.body,
          letterSpacing: -0.2,
        ),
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
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
        ),
        errorStyle: const TextStyle(
          color: AppColors.danger,
          fontSize: AppFontSize.caption,
        ),
        errorMaxLines: 2,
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
            fontSize: AppFontSize.callout,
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
            fontSize: AppFontSize.callout,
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
          fontSize: AppFontSize.subhead,
          letterSpacing: -0.2,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      extensions: [AppSemanticColors(muted: muted, border: border)],
    );
  }
}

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

  double get bottomBarPadding {
    final bottom = MediaQuery.of(this).viewPadding.bottom;
    return bottom > 0 ? bottom + 12 : 24.0;
  }

  Color get primaryText => isDark ? AppColors.primary : AppColors.primaryDeep;

  Color get cardColor =>
      isDark ? AppColors.darkSurface : AppColors.lightSurface;

  Color get elevatedFill =>
      isDark ? AppColors.darkSurfaceAlt : AppColors.lightSurface;

  Color get groupedFill =>
      isDark ? AppColors.darkSurfaceAlt : AppColors.lightBg;

  Color get hairline => isDark ? AppColors.darkBorder : AppColors.lightBorder;

  Color get inverseCard =>
      isDark ? AppColors.lightSurface : AppColors.darkSurface;

  Color get strongText => isDark ? AppColors.darkText : AppColors.lightText;
}
