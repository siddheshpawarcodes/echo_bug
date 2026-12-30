import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'brand_widgets.dart';

/// Colors sampled from the app icon (night indigo, teal, firefly gold, softened to sand), laid
/// out like the reference design: slate cards, gradient tiles, slanted shapes.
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

  /// Text and icons on top of the gold gradient, in both themes.
  static const ink = Color(0xFF24204A);

  /// Record and alert highlights (the firefly's cheeks).
  static const blush = Color(0xFFF1A77F);

  static const _gradientStart = Color(0xFFE4D3AA);
  static const _gradientEnd = Color(0xFFC4AB82);

  LinearGradient get gradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [gradientStart, gradientEnd],
      );

  static const light = AppColors(
    // Gold is unreadable as text on white, so light mode uses indigo.
    primary: Color(0xFF2F315E),
    onPrimary: Colors.white,
    gradientStart: _gradientStart,
    gradientEnd: _gradientEnd,
    surface2: Color(0xFFF3EFE6),
    border: Color(0x1F2F315E),
    textSecondary: Color(0xFF5D5A7A),
    success: Color(0xFF0B7A56),
    navBackground: Colors.white,
  );

  static const dark = AppColors(
    primary: Color(0xFFD8C498),
    onPrimary: ink,
    gradientStart: _gradientStart,
    gradientEnd: _gradientEnd,
    surface2: Color(0xFF3A3E70),
    border: Color(0x29E4D3AA),
    textSecondary: Color(0xFFBDBAD6),
    success: Color(0xFF35E0A6),
    navBackground: Color(0xFF373B6B),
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

/// Style for numerics (percentages, timecodes, decibels, filenames): Poppins
/// with fixed-width digits so changing values don't jitter.
TextStyle appMono(BuildContext context, {double? fontSize, FontWeight? fontWeight, Color? color}) {
  return GoogleFonts.poppins(
    fontFeatures: const [FontFeature.tabularFigures()],
    fontSize: fontSize,
    fontWeight: fontWeight ?? FontWeight.w500,
    color: color ?? Theme.of(context).colorScheme.onSurface,
  );
}

/// Paints [PageBackdrop] behind every page, keeping each platform's transition.
class _BackdropTransitions extends PageTransitionsBuilder {
  const _BackdropTransitions(this.inner);

  final PageTransitionsBuilder inner;

  @override
  Duration get transitionDuration => inner.transitionDuration;

  @override
  Duration get reverseTransitionDuration => inner.reverseTransitionDuration;

  @override
  DelegatedTransitionBuilder? get delegatedTransition => inner.delegatedTransition;

  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> animation,
          Animation<double> secondaryAnimation, Widget child) =>
      inner.buildTransitions(route, context, animation, secondaryAnimation, PageBackdrop(child: child));
}

/// Design tokens + Material 3 light/dark themes for EchoBug (SRS §11).
class AppTheme {
  AppTheme._();

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final tokens = dark ? AppColors.dark : AppColors.light;

    final bg = dark ? const Color(0xFF211F47) : const Color(0xFFFFF9EC);
    final surface = dark ? const Color(0xFF29285A) : Colors.white;
    final text = dark ? const Color(0xFFFFF9EC) : AppColors.ink;
    final error = dark ? const Color(0xFFFF7A70) : const Color(0xFFC0362C);

    final scheme = ColorScheme(
      brightness: brightness,
      primary: tokens.primary,
      onPrimary: tokens.onPrimary,
      secondary: tokens.primary,
      onSecondary: tokens.onPrimary,
      primaryContainer: dark ? const Color(0xFF2E4169) : const Color(0xFFEFE4C8),
      onPrimaryContainer: text,
      error: error,
      onError: dark ? AppColors.ink : Colors.white,
      surface: surface,
      onSurface: text,
      surfaceContainerHighest: tokens.surface2,
      outline: tokens.border,
      onSurfaceVariant: tokens.textSecondary,
    );

    final baseTextTheme = GoogleFonts.poppinsTextTheme(
      ThemeData(brightness: brightness, useMaterial3: true).textTheme,
    ).apply(bodyColor: text, displayColor: text);

    final radius = BorderRadius.circular(12);
    final shape = RoundedRectangleBorder(borderRadius: radius);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      canvasColor: bg,
      scaffoldBackgroundColor: Colors.transparent,
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          for (final e in const PageTransitionsTheme().builders.entries) e.key: _BackdropTransitions(e.value),
        },
      ),
      textTheme: baseTextTheme,
      extensions: [tokens],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: text,
        elevation: 0,
        scrolledUnderElevation: 0,
        // A transparent bar would otherwise get white status icons in both themes.
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarBrightness: brightness,
          statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
        ),
        centerTitle: true,
        titleTextStyle: baseTextTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) => const GradientTile(Icons.chevron_left_rounded),
        closeButtonIconBuilder: (_) => const GradientTile(Icons.close_rounded),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: tokens.gradientEnd,
          foregroundColor: AppColors.ink,
          minimumSize: const Size(0, 52),
          shape: shape,
          backgroundBuilder: (context, states, child) => states.contains(WidgetState.disabled)
              ? child!
              : Ink(
                  decoration: BoxDecoration(gradient: tokens.gradient, borderRadius: radius),
                  child: child,
                ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: tokens.primary,
          side: BorderSide(color: tokens.border),
          minimumSize: const Size(0, 52),
          shape: shape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: tokens.primary),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: tokens.gradientEnd,
        foregroundColor: AppColors.ink,
        shape: shape,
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
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? tokens.primary
              : (dark ? const Color(0xFF4E5286) : const Color(0xFFD5D3E3)),
        ),
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? tokens.onPrimary : Colors.white,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.transparent,
        selectedColor: tokens.primary,
        side: BorderSide(color: tokens.border),
        checkmarkColor: tokens.onPrimary,
        labelStyle: baseTextTheme.labelLarge?.copyWith(
          color: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected) ? tokens.onPrimary : text,
          ),
        ),
        shape: shape,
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
