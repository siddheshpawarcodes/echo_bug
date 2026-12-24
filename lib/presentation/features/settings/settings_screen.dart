import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/auth_providers.dart';
import '../../../core/di/repository_providers.dart';
import '../../../core/di/usecase_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/app_settings.dart';
import '../../../domain/entities/auth_user.dart';
import '../../../domain/entities/enums.dart';
import '../../router/app_router.dart';
import '../../shared/theme_toggle_button.dart';
import '../../shared/user_avatar.dart';

/// Settings — export folder/format, theme, auto-open, logging, cache, reset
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
          // Extra bottom clearance (matches Backdrops' own FAB clearance)
          // so the last card isn't covered by the shell's center RecordFab.
          padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.sm, Spacing.md, 100),
          children: [
            _accountCard(context, ref, user),
            _sectionLabel(context, 'Export'),
            _card(context, [
              _row(
                context,
                icon: Icons.folder_outlined,
                title: 'Folder',
                trailing: Text(
                  s.defaultExportFolder ?? 'Same as source',
                  style: appMono(context, fontSize: 12, color: context.appColors.textSecondary),
                ),
                onTap: () async {
                  final dir = await ref.read(filePickServiceProvider).pickDirectory();
                  if (dir != null) await _update(ref, s.copyWith(defaultExportFolder: dir));
                },
              ),
              _divider(context),
              _row(
                context,
                icon: Icons.audiotrack_outlined,
                title: 'Format',
                trailing: DropdownButton<ExportFormat>(
                  value: s.defaultExportFormat,
                  underline: const SizedBox.shrink(),
                  items: [for (final f in ExportFormat.values) DropdownMenuItem(value: f, child: Text(f.label))],
                  onChanged: (f) {
                    if (f != null) _update(ref, s.copyWith(defaultExportFormat: f));
                  },
                ),
              ),
            ]),
            _sectionLabel(context, 'Appearance'),
            _card(context, [
              Padding(
                padding: const EdgeInsets.all(Spacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Theme', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                    const SizedBox(height: Spacing.sm + 4),
                    _themeSegment(context, ref, s),
                  ],
                ),
              ),
            ]),
            _sectionLabel(context, 'General'),
            _card(context, [
              SwitchListTile(
                secondary: const Icon(Icons.open_in_new),
                title: const Text('Auto-open output folder'),
                subtitle: const Text('Reveal the file after export'),
                value: s.autoOpenOutputFolder,
                onChanged: (v) => _update(ref, s.copyWith(autoOpenOutputFolder: v)),
              ),
              _divider(context),
              SwitchListTile(
                secondary: const Icon(Icons.bug_report_outlined),
                title: const Text('Enable logging'),
                subtitle: const Text('Record diagnostics for troubleshooting'),
                value: s.loggingEnabled,
                onChanged: (v) => _update(ref, s.copyWith(loggingEnabled: v)),
              ),
              _divider(context),
              _row(
                context,
                icon: Icons.explore_outlined,
                title: 'Show app walkthrough',
                subtitle: 'Replay the first-run introduction',
                onTap: () => context.push(Routes.onboarding),
              ),
            ]),
            _sectionLabel(context, 'Storage'),
            _card(context, [
              _row(
                context,
                icon: Icons.cleaning_services_outlined,
                title: 'Clear cache',
                subtitle: 'Remove temporary preview files',
                onTap: () => _clearCache(context, ref),
              ),
            ]),
            _sectionLabel(context, 'Danger zone', color: Theme.of(context).colorScheme.error),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                color: Theme.of(context).colorScheme.error.withValues(alpha: .09),
                border: Border.all(color: Theme.of(context).colorScheme.error.withValues(alpha: .32)),
              ),
              child: _row(
                context,
                icon: Icons.warning_amber_rounded,
                title: 'Reset app',
                subtitle: 'Restore defaults and clear all data',
                color: Theme.of(context).colorScheme.error,
                onTap: () => _resetApp(context, ref),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _accountCard(BuildContext context, WidgetRef ref, AuthUser? user) {
    if (user == null) {
      return _card(context, [
        _row(
          context,
          icon: Icons.login,
          title: 'Sign in with Google',
          subtitle: 'Personalise the app and manage your profile',
          onTap: () => context.push(Routes.login),
        ),
      ]);
    }
    return _card(context, [
      Padding(
        padding: const EdgeInsets.all(Spacing.md),
        child: Row(
          children: [
            UserAvatar(user: user, radius: 28),
            const SizedBox(width: Spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.effectiveName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
                  Text(user.email, style: TextStyle(fontSize: 13, color: context.appColors.textSecondary)),
                ],
              ),
            ),
            TextButton(
              onPressed: () => context.push(Routes.editProfile),
              child: const Text('Edit'),
            ),
          ],
        ),
      ),
      _divider(context),
      _row(context, icon: Icons.logout, title: 'Sign out', onTap: () => _signOut(context, ref)),
    ]);
  }

  Widget _themeSegment(BuildContext context, WidgetRef ref, AppSettings s) {
    final options = [(ThemeMode.system, 'System'), (ThemeMode.light, 'Light'), (ThemeMode.dark, 'Dark')];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          for (final (mode, label) in options)
            Expanded(
              child: GestureDetector(
                onTap: () => _update(ref, s.copyWith(themeMode: mode)),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: s.themeMode == mode ? Theme.of(context).colorScheme.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: s.themeMode == mode ? Colors.white : context.appColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, List<Widget> children) => Container(
        margin: const EdgeInsets.only(bottom: Spacing.lg),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: Theme.of(context).cardTheme.color,
          border: Border.all(color: context.appColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(children: children),
      );

  Widget _row(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    Color? color,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: color ?? context.appColors.textSecondary),
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: color)),
      subtitle: subtitle == null ? null : Text(subtitle),
      trailing: trailing ?? (onTap == null ? null : Icon(Icons.chevron_right, color: color)),
      onTap: onTap,
    );
  }

  Widget _divider(BuildContext context) => Divider(height: 1, color: context.appColors.border);

  Widget _sectionLabel(BuildContext context, String text, {Color? color}) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, Spacing.sm),
        child: Text(
          text.toUpperCase(),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: .6,
            color: color ?? context.appColors.textSecondary,
          ),
        ),
      );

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
            style: FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error),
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
