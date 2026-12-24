import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// "EchoBug Signature" design tokens — a professional audio-tool identity
/// (coral primary, waveform/level-meter motifs, monospace numerals) layered
/// on Material 3. See docs/ui-modernization-plan.md and the EchoBug.dc.html
/// design (Claude Design project "EchoBug Launchpad Redesign").
///
/// Exposed as a [ThemeExtension] because Material's [ColorScheme] has no slot
/// for a "secondary text" tone or a semantic "success" color, and this design
/// leans on both throughout (status pills, active/live states, level meters).
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.primary,
    required this.onPrimary,
    required this.gradientStart,
    required this.gradientEnd,
    required this.surface2,
    required this.border,
    required this.textSecondary,
    required this.success,
    required this.navBackground,
  });

  final Color primary;
  final Color onPrimary;
  final Color gradientStart;
  final Color gradientEnd;
  final Color surface2;
  final Color border;
  final Color textSecondary;
  final Color success;
  final Color navBackground;

  static const _primary = Color(0xFFF2714E);
  static const _onPrimary = Colors.white;
  static const _gradientStart = Color(0xFFFF8A64);
  static const _gradientEnd = Color(0xFFE9502F);

  static const light = AppColors(
    primary: _primary,
    onPrimary: _onPrimary,
    gradientStart: _gradientStart,
    gradientEnd: _gradientEnd,
    surface2: Color(0xFFF6ECE5),
    border: Color(0x145A321E),
    textSecondary: Color(0xFF6E625A),
    success: Color(0xFF0FA579),
    navBackground: Colors.white,
  );

  static const dark = AppColors(
    primary: _primary,
    onPrimary: _onPrimary,
    gradientStart: _gradientStart,
    gradientEnd: _gradientEnd,
    surface2: Color(0xFF202329),
    border: Color(0x12FFFFFF),
    textSecondary: Color(0xFFABA097),
    success: Color(0xFF35E0A6),
    navBackground: Color(0xFF181310),
  );

  @override
  AppColors copyWith({
    Color? primary,
    Color? onPrimary,
    Color? gradientStart,
    Color? gradientEnd,
    Color? surface2,
    Color? border,
    Color? textSecondary,
    Color? success,
    Color? navBackground,
  }) {
    return AppColors(
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      gradientStart: gradientStart ?? this.gradientStart,
      gradientEnd: gradientEnd ?? this.gradientEnd,
      surface2: surface2 ?? this.surface2,
      border: border ?? this.border,
      textSecondary: textSecondary ?? this.textSecondary,
      success: success ?? this.success,
      navBackground: navBackground ?? this.navBackground,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      gradientStart: Color.lerp(gradientStart, other.gradientStart, t)!,
      gradientEnd: Color.lerp(gradientEnd, other.gradientEnd, t)!,
      surface2: Color.lerp(surface2, other.surface2, t)!,
      border: Color.lerp(border, other.border, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      success: Color.lerp(success, other.success, t)!,
      navBackground: Color.lerp(navBackground, other.navBackground, t)!,
    );
  }
}

/// Convenience accessor: `context.appColors.textSecondary`.
extension AppColorsX on BuildContext {
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}

/// Monospace text style for numerics — percentages, timecodes, decibels,
/// filenames — so metrics read like readouts on audio gear.
TextStyle appMono(BuildContext context, {double? fontSize, FontWeight? fontWeight, Color? color}) {
  return GoogleFonts.ibmPlexMono(
    fontSize: fontSize,
    fontWeight: fontWeight ?? FontWeight.w500,
    color: color ?? Theme.of(context).colorScheme.onSurface,
  );
}

/// Design tokens + Material 3 light/dark themes for EchoBug (SRS §11).
class AppTheme {
  AppTheme._();

  /// Public so the music player can derive its scheme from the brand color.
  static const Color brandSeed = AppColors._primary;

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final tokens = dark ? AppColors.dark : AppColors.light;

    final bg = dark ? const Color(0xFF0E0F12) : const Color(0xFFF8F4F0);
    final surface = dark ? const Color(0xFF16181D) : Colors.white;
    final text = dark ? const Color(0xFFF5F1ED) : const Color(0xFF241C16);
    const error = Color(0xFFE5484D);

    final scheme = ColorScheme(
      brightness: brightness,
      primary: tokens.primary,
      onPrimary: tokens.onPrimary,
      secondary: tokens.primary,
      onSecondary: tokens.onPrimary,
      error: error,
      onError: Colors.white,
      surface: surface,
      onSurface: text,
      surfaceContainerHighest: tokens.surface2,
      outline: tokens.border,
      onSurfaceVariant: tokens.textSecondary,
    );

    final baseTextTheme = GoogleFonts.robotoFlexTextTheme(
      ThemeData(brightness: brightness, useMaterial3: true).textTheme,
    ).apply(bodyColor: text, displayColor: text);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      textTheme: baseTextTheme,
      extensions: [tokens],
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: text,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: baseTextTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: tokens.primary,
          foregroundColor: tokens.onPrimary,
          minimumSize: const Size(0, 52),
          shape: const StadiumBorder(),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: tokens.primary,
          side: BorderSide(color: tokens.border),
          minimumSize: const Size(0, 52),
          shape: const StadiumBorder(),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: tokens.primary),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: tokens.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.surface2,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: tokens.navBackground,
        surfaceTintColor: Colors.transparent,
        indicatorColor: tokens.primary.withValues(alpha: 0.16),
        indicatorShape: const StadiumBorder(),
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? tokens.primary : tokens.textSecondary,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: states.contains(WidgetState.selected) ? tokens.primary : tokens.textSecondary,
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? tokens.primary
              : (dark ? const Color(0xFF3A3F49) : const Color(0xFFCFD6E4)),
        ),
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.transparent,
        selectedColor: tokens.primary,
        side: BorderSide(color: tokens.border),
        labelStyle: TextStyle(fontWeight: FontWeight.w600, color: text),
        shape: const StadiumBorder(),
      ),
      dividerTheme: DividerThemeData(color: tokens.border, space: 1),
      popupMenuTheme: PopupMenuThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: dark ? Colors.white : const Color(0xFF241C16),
        contentTextStyle: TextStyle(color: dark ? const Color(0xFF241C16) : Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

/// Spacing scale used across the UI for consistent layout.
class Spacing {
  Spacing._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}
