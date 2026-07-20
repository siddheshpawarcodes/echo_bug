import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/di/repository_providers.dart';
import '../../../core/di/usecase_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/background_profile.dart';
import '../../../domain/entities/enums.dart';
import '../../router/app_router.dart';
import '../../shared/equalizer_bars.dart';
import '../../shared/theme_toggle_button.dart';

/// Lifts this screen's FAB clear of the shell's center-docked RecordFab,
/// which pokes up above the bottom nav bar and would otherwise overlap the
/// default bottom-right dock.
class _AboveRecordFabLocation extends FloatingActionButtonLocation {
  const _AboveRecordFabLocation();

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry scaffoldGeometry) {
    final base = FloatingActionButtonLocation.endFloat.getOffset(scaffoldGeometry);
    return Offset(base.dx, base.dy - 40);
  }
}

/// Backdrops — the saved background-music profiles (SRS §11.3). Domain/code
/// name stays `BackgroundProfile`; the UI calls these "Backdrops".
class ProfilesScreen extends ConsumerStatefulWidget {
  const ProfilesScreen({super.key});

  @override
  ConsumerState<ProfilesScreen> createState() => _ProfilesScreenState();
}

class _ProfilesScreenState extends ConsumerState<ProfilesScreen> {
  final _player = AudioPlayer();
  final _searchController = TextEditingController();
  String? _playingId;
  ExportFormat? _formatFilter;
  String _query = '';

  @override
  void dispose() {
    _player.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _togglePlay(BackgroundProfile profile) async {
    final path = profile.musicFilePath;
    if (path == null) return;
    if (_playingId == profile.id) {
      await _player.pause();
      setState(() => _playingId = null);
      return;
    }
    await _player.setFilePath(path);
    setState(() => _playingId = profile.id);
    await _player.play();
    _player.playerStateStream.firstWhere((s) => s.processingState == ProcessingState.completed).then((_) {
      if (mounted && _playingId == profile.id) setState(() => _playingId = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final profilesAsync = ref.watch(profilesProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Backdrops'),
        actions: [
          IconButton(
            tooltip: 'Import backdrop',
            icon: const Icon(Icons.file_download_outlined),
            onPressed: () => _import(context, ref),
          ),
          const ThemeToggleButton(),
          const SizedBox(width: Spacing.xs),
        ],
      ),
      body: profilesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load backdrops: $e')),
        data: (profiles) {
          if (profiles.isEmpty) {
            return const Center(child: Text('No backdrops yet. Tap + to create one.'));
          }
          final query = _query.trim().toLowerCase();
          final filtered = profiles
              .where((p) => _formatFilter == null || p.exportFormat == _formatFilter)
              .where((p) => query.isEmpty || p.name.toLowerCase().contains(query))
              .toList();
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.md, Spacing.md, 0),
                sliver: SliverToBoxAdapter(child: _searchField()),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.sm, Spacing.md, 0),
                sliver: SliverToBoxAdapter(child: _formatChips()),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.md, Spacing.md, 100),
                sliver: filtered.isEmpty
                    ? const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: Spacing.xl),
                          child: Center(child: Text('No backdrops match your search.')),
                        ),
                      )
                    : SliverGrid(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: Spacing.md,
                          crossAxisSpacing: Spacing.md,
                          childAspectRatio: 0.82,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, i) => _BackdropCard(
                            profile: filtered[i],
                            playing: _playingId == filtered[i].id,
                            onTogglePlay: () => _togglePlay(filtered[i]),
                          ),
                          childCount: filtered.length,
                        ),
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(Routes.profileEdit),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New backdrop'),
      ),
      floatingActionButtonLocation: const _AboveRecordFabLocation(),
    );
  }

  Widget _searchField() {
    return TextField(
      controller: _searchController,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search backdrops',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: _query.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.clear_rounded),
                tooltip: 'Clear search',
                onPressed: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
              ),
      ),
      onChanged: (value) => setState(() => _query = value),
    );
  }

  Widget _formatChips() {
    final options = <ExportFormat?>[null, ...ExportFormat.values];
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: Spacing.sm),
        itemBuilder: (context, i) {
          final fmt = options[i];
          final label = fmt == null ? 'All' : fmt.name.toUpperCase();
          return ChoiceChip(
            label: Text(label),
            selected: _formatFilter == fmt,
            onSelected: (_) => setState(() => _formatFilter = fmt),
          );
        },
      ),
    );
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final result = await ref.read(importProfileUseCaseProvider).call();
    if (!context.mounted) return;
    result.fold(
      (profile) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(profile == null ? 'Import cancelled' : 'Imported "${profile.name}"'),
        ),
      ),
      (failure) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failure.message))),
    );
  }
}

class _BackdropCard extends ConsumerWidget {
  const _BackdropCard({required this.profile, required this.playing, required this.onTogglePlay});

  final BackgroundProfile profile;
  final bool playing;
  final VoidCallback onTogglePlay;

  // Stable hue per backdrop, derived from its id so cards keep a consistent
  // color band across rebuilds without needing a domain-level color field.
  int get _hue => (profile.id.hashCode.abs() % 360);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final hue = HSLColor.fromAHSL(1, _hue.toDouble(), 0.55, dark ? 0.24 : 0.88).toColor();
    final hue2 = HSLColor.fromAHSL(1, (_hue + 22) % 360, 0.5, dark ? 0.15 : 0.80).toColor();
    final dot = HSLColor.fromAHSL(1, _hue.toDouble(), 0.65, dark ? 0.62 : 0.42).toColor();

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: context.appColors.border),
        color: Theme.of(context).cardTheme.color,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SizedBox(
              width: double.infinity,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(colors: [hue, hue2]))),
                  ),
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 10,
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: EqualizerBars(active: playing, barCount: 20, height: 34, barWidth: 3, color: dot),
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: IconButton(
                      tooltip: 'More',
                      constraints: const BoxConstraints.tightFor(width: 30, height: 30),
                      padding: EdgeInsets.zero,
                      style: IconButton.styleFrom(backgroundColor: Colors.black.withValues(alpha: .18)),
                      icon: const Icon(Icons.more_vert_rounded, color: Colors.white, size: 18),
                      onPressed: () => _openMenu(context, ref),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(Spacing.sm + 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profile.name,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: Spacing.sm),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${profile.exportFormat.name.toUpperCase()} · ${profile.musicVolume}%',
                        style: appMono(context, fontSize: 11, color: context.appColors.textSecondary),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Preview',
                      constraints: const BoxConstraints.tightFor(width: 34, height: 34),
                      padding: EdgeInsets.zero,
                      icon: Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                          size: 18, color: Theme.of(context).colorScheme.primary),
                      style: IconButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: .14),
                        shape: const CircleBorder(),
                      ),
                      onPressed: profile.musicFilePath == null ? null : onTogglePlay,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openMenu(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.tune_rounded),
              title: const Text('Edit / Calibrate'),
              onTap: () {
                Navigator.pop(ctx);
                context.push('${Routes.profileEdit}/${profile.id}');
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy_rounded),
              title: const Text('Duplicate'),
              onTap: () async {
                Navigator.pop(ctx);
                await ref.read(duplicateProfileUseCaseProvider).call(profile.id);
              },
            ),
            ListTile(
              leading: const Icon(Icons.ios_share_rounded),
              title: const Text('Export'),
              onTap: () async {
                Navigator.pop(ctx);
                await ref.read(exportProfileUseCaseProvider).call(profile);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded),
              title: const Text('Delete'),
              onTap: () async {
                Navigator.pop(ctx);
                final confirmed = await _confirmDelete(context);
                if (confirmed ?? false) {
                  await ref.read(deleteProfileUseCaseProvider).call(profile.id);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context) => showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Delete backdrop?'),
          content: Text('"${profile.name}" will be permanently removed.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
          ],
        ),
      );
}
