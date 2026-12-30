import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/repository_providers.dart';
import '../../core/di/usecase_providers.dart';

/// Quick light/dark toggle shown in screen app bars — a shortcut alongside
/// the full System/Light/Dark control on the Settings screen.
class ThemeToggleButton extends ConsumerWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsStreamProvider).valueOrNull;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return IconButton(
      tooltip: 'Toggle theme',
      icon: Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
      style: IconButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      onPressed: settings == null
          ? null
          : () => ref.read(updateSettingsUseCaseProvider).call(
                settings.copyWith(themeMode: isDark ? ThemeMode.light : ThemeMode.dark),
              ),
    );
  }
}
