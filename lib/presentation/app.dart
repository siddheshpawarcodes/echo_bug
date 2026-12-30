import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../core/constants/app_constants.dart';
import '../core/di/app_providers.dart';
import '../core/di/repository_providers.dart';
import '../core/theme/app_theme.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'router/app_router.dart';
import 'shared/navigation/app_lifecycle_observer.dart';

/// Root application widget (SRS §9, §12).
class EchoBugApp extends StatelessWidget {
  const EchoBugApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Screens size their spacing against this 375x812 canvas.
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        // All text scales here: ScreenUtil shrinks it on small screens (never
        // grows it), on top of the user's own font size.
        final media = MediaQuery.of(context);
        // shortcut: font size is capped at 1.4x, raise it once every screen reflows beyond that.
        final system = min(media.textScaler.scale(14) / 14, 1.4);
        return MediaQuery(
          data: media.copyWith(textScaler: TextScaler.linear(system * min(ScreenUtil().scaleText, 1.0))),
          child: const AppLifecycleObserver(child: _App()),
        );
      },
    );
  }
}

/// Status-bar icons that contrast with the theme, for screens with no app bar.
Widget _statusIcons(BuildContext context, Widget? child) => AnnotatedRegion<SystemUiOverlayStyle>(
      value: Theme.of(context).appBarTheme.systemOverlayStyle!,
      child: child!,
    );

class _App extends ConsumerWidget {
  const _App();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final settingsAsync = ref.watch(settingsStreamProvider);

    // First run only: show the walkthrough in place of the router until it's
    // dismissed, which persists `hasSeenOnboarding` and lets this rebuild into
    // the normal app. While settings are still loading, hold on a blank frame
    // rather than flashing the router first.
    if (settingsAsync.isLoading) {
      // Needs the app theme: the next frame still paints with it, and screens require AppColors.
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        builder: _statusIcons,
        home: const SizedBox.shrink(),
      );
    }
    if (settingsAsync.valueOrNull?.hasSeenOnboarding == false) {
      return MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        builder: _statusIcons,
        home: const OnboardingScreen(),
      );
    }

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      builder: _statusIcons,
      routerConfig: appRouter,
    );
  }
}
