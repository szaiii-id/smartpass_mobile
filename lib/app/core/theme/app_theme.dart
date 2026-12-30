import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

/// Font families bundled in `assets/fonts`.
abstract final class AppFonts {
  static const sans = 'Inter';
  static const display = sans;
  static const mono = 'JetBrains Mono';
}

/// SmartPass v4, Sasirangan Press.
///
/// Widgets must read these through `context.colors` (a [ThemeExtension]),
/// never as global constants, so light and dark stay in sync.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.brand,
    required this.brandPressed,
    required this.onBrand,
    required this.brandSoft,
    required this.canvas,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.ink,
    required this.slate,
    required this.muted,
    required this.accent,
    required this.accentSoft,
    required this.success,
    required this.successBg,
    required this.warning,
    required this.warningBg,
    required this.danger,
    required this.dangerBg,
    required this.inverseSurface,
    required this.onInverseSurface,
    required this.navSurface,
    required this.paper,
  });

  final Color brand;
  final Color brandPressed;
  final Color onBrand;
  final Color brandSoft;
  final Color canvas;
  final Color surface;

  /// Nested surfaces: steppers, tracks, secondary chips.
  final Color surfaceAlt;
  final Color border;
  final Color ink;
  final Color slate;
  final Color muted;

  /// Vermilion / coral signal colour for prices, warnings and accent marks.
  final Color accent;
  final Color accentSoft;
  final Color success;
  final Color successBg;
  final Color warning;
  final Color warningBg;
  final Color danger;
  final Color dangerBg;
  final Color inverseSurface;
  final Color onInverseSurface;

  /// Bottom navigation background (slightly deeper than canvas in dark mode).
  final Color navSurface;

  /// Warm paper used for printed-ticket surfaces, in either theme.
  final Color paper;

  // Printed tickets and camera overlays keep the same contrast in both modes.
  Color get qrInk => const Color(0xFF000000);
  Color get gold => const Color(0xFFFFB639);
  Color get scanSuccess => const Color(0xFF15B87A);
  Color get scanFailure => const Color(0xFFF65044);

  static const light = AppColors(
    brand: Color(0xFF006D52),
    brandPressed: Color(0xFF005440),
    onBrand: Color(0xFFFFFFFF),
    brandSoft: Color(0xFFD3EFE2),
    canvas: Color(0xFFF4F5EF),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFECF3EE),
    border: Color(0xFFD8E5DF),
    ink: Color(0xFF052D27),
    slate: Color(0xFF36584D),
    muted: Color(0xFF526960),
    accent: Color(0xFFE85A23),
    accentSoft: Color(0xFFF6DDD3),
    success: Color(0xFF1E7A4F),
    successBg: Color(0xFFDDECE2),
    warning: Color(0xFF7A5210),
    warningBg: Color(0xFFF6E4C3),
    danger: Color(0xFFB83A2A),
    dangerBg: Color(0xFFF6DDD3),
    inverseSurface: Color(0xFF002824),
    onInverseSurface: Color(0xFFFFFFFF),
    navSurface: Color(0xFFFFFFFF),
    paper: Color(0xFFFFFEF9),
  );

  static const dark = AppColors(
    brand: Color(0xFF58EBB2),
    brandPressed: Color(0xFF1AC68D),
    onBrand: Color(0xFF002F28),
    brandSoft: Color(0xFF145743),
    canvas: Color(0xFF00201E),
    surface: Color(0xFF103B35),
    surfaceAlt: Color(0xFF17463D),
    border: Color(0xFF28564D),
    ink: Color(0xFFFFFFFF),
    slate: Color(0xFFD8EBE4),
    muted: Color(0xFFB4D1C9),
    accent: Color(0xFFF08A5D),
    accentSoft: Color(0xFF3D211C),
    success: Color(0xFF6FCF97),
    successBg: Color(0xFF173A2B),
    warning: Color(0xFFF0C36D),
    warningBg: Color(0xFF3A2F1A),
    danger: Color(0xFFF08D7C),
    dangerBg: Color(0xFF3D211C),
    inverseSurface: Color(0xFF002824),
    onInverseSurface: Color(0xFFFFFFFF),
    navSurface: Color(0xFF062E29),
    paper: Color(0xFFFFFEF9),
  );

  @override
  AppColors copyWith({
    Color? brand,
    Color? brandPressed,
    Color? onBrand,
    Color? brandSoft,
    Color? canvas,
    Color? surface,
    Color? surfaceAlt,
    Color? border,
    Color? ink,
    Color? slate,
    Color? muted,
    Color? accent,
    Color? accentSoft,
    Color? success,
    Color? successBg,
    Color? warning,
    Color? warningBg,
    Color? danger,
    Color? dangerBg,
    Color? inverseSurface,
    Color? onInverseSurface,
    Color? navSurface,
    Color? paper,
  }) {
    return AppColors(
      brand: brand ?? this.brand,
      brandPressed: brandPressed ?? this.brandPressed,
      onBrand: onBrand ?? this.onBrand,
      brandSoft: brandSoft ?? this.brandSoft,
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      border: border ?? this.border,
      ink: ink ?? this.ink,
      slate: slate ?? this.slate,
      muted: muted ?? this.muted,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      success: success ?? this.success,
      successBg: successBg ?? this.successBg,
      warning: warning ?? this.warning,
      warningBg: warningBg ?? this.warningBg,
      danger: danger ?? this.danger,
      dangerBg: dangerBg ?? this.dangerBg,
      inverseSurface: inverseSurface ?? this.inverseSurface,
      onInverseSurface: onInverseSurface ?? this.onInverseSurface,
      navSurface: navSurface ?? this.navSurface,
      paper: paper ?? this.paper,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      brand: Color.lerp(brand, other.brand, t)!,
      brandPressed: Color.lerp(brandPressed, other.brandPressed, t)!,
      onBrand: Color.lerp(onBrand, other.onBrand, t)!,
      brandSoft: Color.lerp(brandSoft, other.brandSoft, t)!,
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      border: Color.lerp(border, other.border, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      slate: Color.lerp(slate, other.slate, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      success: Color.lerp(success, other.success, t)!,
      successBg: Color.lerp(successBg, other.successBg, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningBg: Color.lerp(warningBg, other.warningBg, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerBg: Color.lerp(dangerBg, other.dangerBg, t)!,
      inverseSurface: Color.lerp(inverseSurface, other.inverseSurface, t)!,
      onInverseSurface: Color.lerp(
        onInverseSurface,
        other.onInverseSurface,
        t,
      )!,
      navSurface: Color.lerp(navSurface, other.navSurface, t)!,
      paper: Color.lerp(paper, other.paper, t)!,
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get colors =>
      Theme.of(this).extension<AppColors>() ?? AppColors.light;
}

/// Inter for headings and controls, JetBrains Mono for ticket data.
extension AppTextStyles on BuildContext {
  TextStyle display(
    double size, {
    FontWeight weight = FontWeight.w800,
    Color? color,
    double? height,
    double? letterSpacing,
  }) => TextStyle(
    fontFamily: AppFonts.display,
    fontSize: size,
    fontWeight: weight,
    color: color ?? colors.ink,
    height: height,
    letterSpacing: letterSpacing ?? -size * 0.04,
  );

  TextStyle sans(
    double size, {
    FontWeight weight = FontWeight.w500,
    Color? color,
    double? height,
    double? letterSpacing,
  }) => TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: size,
    fontWeight: weight,
    color: color ?? colors.ink,
    height: height,
    letterSpacing: letterSpacing,
  );

  TextStyle mono(
    double size, {
    FontWeight weight = FontWeight.w600,
    Color? color,
    double? height,
    double? letterSpacing,
  }) => TextStyle(
    fontFamily: AppFonts.mono,
    fontSize: size,
    fontWeight: weight,
    color: color ?? colors.ink,
    height: height,
    letterSpacing: letterSpacing,
  );
}

/// Motion helper that honours the platform's "remove animations" setting.
Duration appMotion(BuildContext context, Duration duration) =>
    MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;

abstract class AppTheme {
  static final ThemeData light = _build(AppColors.light, Brightness.light);

  static final ThemeData dark = _build(AppColors.dark, Brightness.dark);

  static ThemeData _build(AppColors colors, Brightness brightness) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: colors.brand,
          brightness: brightness,
        ).copyWith(
          primary: colors.brand,
          onPrimary: colors.onBrand,
          primaryContainer: colors.brandSoft,
          onPrimaryContainer: colors.ink,
          secondary: colors.accent,
          onSecondary: colors.paper,
          secondaryContainer: colors.accentSoft,
          onSecondaryContainer: colors.ink,
          surface: colors.canvas,
          onSurface: colors.ink,
          onSurfaceVariant: colors.muted,
          outline: colors.muted,
          outlineVariant: colors.border,
          error: colors.danger,
          errorContainer: colors.dangerBg,
          onErrorContainer: colors.danger,
        );
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: AppFonts.sans,
      extensions: [colors],
    );

    return base.copyWith(
      scaffoldBackgroundColor: colors.canvas,
      textTheme: base.textTheme.apply(
        fontFamily: AppFonts.sans,
        bodyColor: colors.ink,
        displayColor: colors.ink,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: colors.canvas,
        foregroundColor: colors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          fontFamily: AppFonts.display,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: colors.ink,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        hintStyle: TextStyle(
          fontFamily: AppFonts.sans,
          color: colors.muted,
          fontSize: 13.5,
        ),
        labelStyle: TextStyle(
          fontFamily: AppFonts.sans,
          color: colors.muted,
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
        ),
        prefixIconColor: colors.muted,
        suffixIconColor: colors.muted,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 15,
        ),
        border: _inputBorder(colors.border),
        enabledBorder: _inputBorder(colors.border),
        focusedBorder: _inputBorder(colors.brand, width: 1.5),
        errorBorder: _inputBorder(colors.danger),
        focusedErrorBorder: _inputBorder(colors.danger, width: 1.5),
        errorStyle: TextStyle(
          fontFamily: AppFonts.sans,
          color: colors.danger,
          fontSize: 11.5,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 52),
          backgroundColor: colors.brand,
          foregroundColor: colors.onBrand,
          disabledBackgroundColor: colors.border,
          disabledForegroundColor: colors.slate,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(32),
          ),
          textStyle: const TextStyle(
            fontFamily: AppFonts.sans,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          foregroundColor: colors.ink,
          side: BorderSide(color: colors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: AppFonts.sans,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.brand,
          textStyle: const TextStyle(
            fontFamily: AppFonts.sans,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colors.surface,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: colors.border),
        ),
      ),
      dividerTheme: DividerThemeData(color: colors.border, thickness: 1),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: TextStyle(
          fontFamily: AppFonts.display,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: colors.ink,
        ),
        contentTextStyle: TextStyle(
          fontFamily: AppFonts.sans,
          fontSize: 13.5,
          color: colors.slate,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.ink,
        contentTextStyle: TextStyle(
          fontFamily: AppFonts.sans,
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: colors.canvas,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.brand,
        linearTrackColor: colors.surfaceAlt,
        circularTrackColor: colors.surfaceAlt,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.brand,
        selectionColor: colors.brand.withValues(alpha: 0.24),
        selectionHandleColor: colors.brand,
      ),
    );
  }

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
