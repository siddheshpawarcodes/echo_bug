import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/di/auth_providers.dart';
import '../../../core/di/repository_providers.dart';
import '../../../core/di/usecase_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/brand_widgets.dart';
import '../../../domain/entities/app_settings.dart';
import '../../../domain/entities/auth_user.dart';
import '../../router/app_router.dart';
import '../../shared/theme_toggle_button.dart';
import '../../shared/user_avatar.dart';

/// Settings — export folder, open-after-export, theme, cache, reset
/// (SRS §11.6). Persisted via the settings repository.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _update(WidgetRef ref, AppSettings next) =>
      ref.read(updateSettingsUseCaseProvider).call(next);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsStreamProvider);
    final user = ref.watch(currentUserProvider).valueOrNull;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings'), actions: const [ThemeToggleButton(), SizedBox(width: Spacing.xs)]),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load settings: $e')),
        data: (s) => ListView(
          padding: EdgeInsets.fromLTRB(
              Spacing.md, Spacing.sm, Spacing.md, Spacing.lg + MediaQuery.paddingOf(context).bottom),
          children: [
            _accountBanner(context, ref, user),
            _gap,
            _exportCard(context, ref, s),
            _gap,
            _themeCard(context, ref, s),
            _gap,
            _tileRow(
              _tile(
                context,
                icon: Icons.explore_outlined,
                label: 'Walkthrough',
                hint: 'Replay the first-run introduction',
                onTap: () => context.push(Routes.onboarding),
              ),
              _tile(
                context,
                icon: Icons.cleaning_services_outlined,
                label: 'Clear cache',
                hint: 'Remove temporary preview files',
                onTap: () => _clearCache(context, ref),
              ),
            ),
            _gap,
            _resetCard(context, ref),
          ],
        ),
      ),
    );
  }

  static const _gap = SizedBox(height: 10);

  /// Gold banner: the signed-in profile, or the invitation to sign in.
  Widget _accountBanner(BuildContext context, WidgetRef ref, AuthUser? user) {
    final filled = FilledButton.styleFrom(
      backgroundColor: AppColors.ink,
      foregroundColor: context.appColors.gradientStart,
      minimumSize: const Size(0, 44),
      // Drops the theme's gold gradient, which would hide the ink fill.
      backgroundBuilder: (_, _, child) => child!,
    );
    return DecoratedBox(
      decoration: ShapeDecoration(
        gradient: context.appColors.gradient,
        shape: const SlantedBorder(rise: 14, radius: 22),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Spacing.md, 30, Spacing.md, 28),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: AppColors.ink),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: user == null
                ? [
                    const Text('Make it yours', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20)),
                    const SizedBox(height: Spacing.xs),
                    const Text('Sign in with Google to personalise the app and manage your profile'),
                    const SizedBox(height: Spacing.sm + 4),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: FilledButton(
                        style: filled,
                        onPressed: () => context.push(Routes.login),
                        child: const Text('Sign in'),
                      ),
                    ),
                  ]
                : [
                    Row(
                      children: [
                        UserAvatar(user: user, radius: 28),
                        const SizedBox(width: Spacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(user.effectiveName,
                                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
                              Text(user.email, style: const TextStyle(fontSize: 13)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: Spacing.sm + 4),
                    Wrap(
                      spacing: Spacing.sm,
                      children: [
                        FilledButton(
                          style: filled,
                          onPressed: () => context.push(Routes.editProfile),
                          child: const Text('Edit profile'),
                        ),
                        TextButton(
                          style: TextButton.styleFrom(foregroundColor: AppColors.ink),
                          onPressed: () => _signOut(context, ref),
                          child: const Text('Sign out'),
                        ),
                      ],
                    ),
                  ],
          ),
        ),
      ),
    );
  }

  Widget _exportCard(BuildContext context, WidgetRef ref, AppSettings s) => GlassCard(
        margin: EdgeInsets.zero,
        child: Column(
          children: [
            ListTile(
              leading: const GradientTile(Icons.folder_outlined),
              title: const Text('Export folder', style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(
                s.defaultExportFolder ??
                    '${Platform.isIOS ? 'Files app → EchoBug' : 'Phone storage'} → '
                        '${AppConstants.outputFolderName}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              // iOS gives no lasting write access to a picked folder, so there
              // is nothing to choose there.
              trailing: s.defaultExportFolder != null
                  ? IconButton(
                      tooltip: 'Use the default folder',
                      icon: const Icon(Icons.close),
                      onPressed: () => _update(ref, s.copyWith(defaultExportFolder: null)),
                    )
                  : (Platform.isIOS ? null : const Icon(Icons.chevron_right)),
              onTap: Platform.isIOS
                  ? null
                  : () async {
                      final dir = await ref.read(filePickServiceProvider).pickDirectory();
                      if (dir != null) await _update(ref, s.copyWith(defaultExportFolder: dir));
                    },
            ),
            MergeSemantics(
              child: Semantics(
                toggled: s.autoOpenOutputFolder,
                child: ListTile(
                  leading: const GradientTile(Icons.open_in_new),
                  title: const Text('Open file after export', style: TextStyle(fontWeight: FontWeight.w600)),
                  trailing: _slantSwitch(context, s.autoOpenOutputFolder),
                  onTap: () => _update(ref, s.copyWith(autoOpenOutputFolder: !s.autoOpenOutputFolder)),
                ),
              ),
            ),
          ],
        ),
      );

  Widget _themeCard(BuildContext context, WidgetRef ref, AppSettings s) => GlassCard(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Theme', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
            const SizedBox(height: Spacing.sm),
            _segments(
              context,
              const [(ThemeMode.system, 'System'), (ThemeMode.light, 'Light'), (ThemeMode.dark, 'Dark')],
              s.themeMode,
              (mode) => _update(ref, s.copyWith(themeMode: mode)),
            ),
          ],
        ),
      );

  /// Slanted buttons side by side, the selected one in gold.
  Widget _segments<T>(
      BuildContext context, List<(T, String)> options, T selected, ValueChanged<T> onSelected) {
    return Row(
      spacing: 6,
      children: [
        for (final (value, label) in options)
          Expanded(
            child: Semantics(
              button: true,
              selected: value == selected,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelected(value),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  constraints: const BoxConstraints(minHeight: 48),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
                  decoration: ShapeDecoration(
                    shape: const SlantedBorder(rise: 4, radius: 10),
                    color: value == selected ? null : Theme.of(context).colorScheme.surfaceContainerHighest,
                    gradient: value == selected ? context.appColors.gradient : null,
                  ),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: value == selected ? AppColors.ink : context.appColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// Two tiles of equal height.
  Widget _tileRow(Widget left, Widget right) => IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [Expanded(child: left), Expanded(child: right)],
        ),
      );

  /// A square glass button.
  Widget _tile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String hint,
    required VoidCallback onTap,
  }) {
    return MergeSemantics(
      child: Semantics(
        button: true,
        hint: hint,
        child: GlassCard(
          margin: EdgeInsets.zero,
          onTap: onTap,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GradientTile(icon),
              const SizedBox(height: 10),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  /// Drawing only; the row around it takes the tap.
  Widget _slantSwitch(BuildContext context, bool on) {
    final theme = Theme.of(context).switchTheme;
    final states = {if (on) WidgetState.selected};
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 44,
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 3),
      // The thumb rides higher on the right, following the tilt.
      alignment: on ? const Alignment(1, -.4) : const Alignment(-1, .4),
      decoration: ShapeDecoration(
        shape: const SlantedBorder(rise: 3, radius: 6),
        color: theme.trackColor?.resolve(states),
      ),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: const SlantedBorder(rise: 2, radius: 5),
          color: theme.thumbColor?.resolve(states),
        ),
        child: const SizedBox.square(dimension: 16),
      ),
    );
  }

  Widget _resetCard(BuildContext context, WidgetRef ref) {
    final error = Theme.of(context).colorScheme.error;
    return GlassCard(
      margin: EdgeInsets.zero,
      tint: error,
      child: ListTile(
        leading: Icon(Icons.warning_amber_rounded, color: error),
        title: Text('Reset app', style: TextStyle(fontWeight: FontWeight.w600, color: error)),
        subtitle: const Text('Restore defaults and clear all data'),
        trailing: Icon(Icons.chevron_right, color: error),
        onTap: () => _resetApp(context, ref),
      ),
    );
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('Your profile stays on this device and is restored '
            'when you sign back in.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sign out')),
        ],
      ),
    );
    if (ok ?? false) await ref.read(signOutUseCaseProvider).call();
  }

  Future<void> _clearCache(BuildContext context, WidgetRef ref) async {
    final count = await ref.read(maintenanceServiceProvider).clearCache();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Cleared $count cached preview file(s).')),
      );
    }
  }

  Future<void> _resetApp(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset app?'),
        content: const Text(
            'This clears all backdrops, settings, history, and recent files, then '
            'restores the built-in backdrops. Exported files are not deleted.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
              backgroundBuilder: (_, _, child) => child!,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok ?? false) {
      await ref.read(maintenanceServiceProvider).resetApp();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('App reset to defaults.')),
        );
      }
    }
  }
}
