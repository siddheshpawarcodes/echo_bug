import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

import '../../../core/di/auth_providers.dart';
import '../../../core/di/repository_providers.dart';
import '../../../core/di/usecase_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/auth_user.dart';
import '../../../domain/entities/background_profile.dart';
import '../../../domain/entities/enums.dart';
import '../../../domain/entities/history_entry.dart';
import '../../router/app_router.dart';
import '../../shared/audio_seek_bar.dart';
import '../../shared/cover_image_card.dart';
import '../../shared/navigation/navigation_dialogs.dart';
import '../../shared/navigation/processing_status.dart';
import '../../shared/equalizer_bars.dart';
import '../../shared/theme_toggle_button.dart';
import '../../shared/user_avatar.dart';
import '../batch/batch_controller.dart';
import '../dataset_batch/dataset_batch_controller.dart';
import '../processing/single_apply_controller.dart';
import 'home_controller.dart';

/// Home — "Launchpad": quick-start hero for a single file, shortcuts into
/// Batch/Dataset, the active backdrop, and recent exports (SRS §11.1).
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _player = AudioPlayer();
  String? _playingId;
  bool _previewBusy = false;
  bool _hasPreview = false;

  /// Optional cover art embedded in this export.
  String? _thumbnailPath;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _togglePlay(String id, String path) async {
    if (_playingId == id) {
      await _player.pause();
      setState(() => _playingId = null);
      return;
    }
    await _player.setFilePath(path);
    // The player is shared, so the preview bar no longer refers to what's loaded.
    setState(() {
      _playingId = id;
      _hasPreview = false;
    });
    unawaited(_player.play());
    _player.playerStateStream.firstWhere((s) => s.processingState == ProcessingState.completed).then((_) {
      if (mounted && _playingId == id) setState(() => _playingId = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final home = ref.watch(homeControllerProvider);
    final profilesAsync = ref.watch(profilesProvider);
    final user = ref.watch(currentUserProvider).valueOrNull;
    final colors = context.appColors;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          // Extra bottom clearance (matches Backdrops' own FAB clearance)
          // so the last card isn't covered by the shell's center RecordFab.
          padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.sm, Spacing.md, 100),
          children: [
            _topRow(user),
            const SizedBox(height: Spacing.md),
            _runningJobBanner(),
            profilesAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: Spacing.lg),
                child: LinearProgressIndicator(),
              ),
              error: (e, _) => Text('Could not load backdrops: $e'),
              data: (profiles) => _heroCard(home, profiles, colors),
            ),
            if (home.file != null) ...[
              const SizedBox(height: Spacing.md),
              CoverImageCard(
                path: _thumbnailPath,
                onPick: _pickThumbnail,
                onClear: () => setState(() => _thumbnailPath = null),
              ),
            ],
            if (_hasPreview) ...[
              const SizedBox(height: Spacing.sm),
              _previewPlayer(),
            ],
            const SizedBox(height: Spacing.md),
            _quickActionsRow(context),
            const SizedBox(height: Spacing.lg),
            profilesAsync.maybeWhen(
              data: (profiles) => _activeBackdrop(home, profiles),
              orElse: () => const SizedBox.shrink(),
            ),
            const SizedBox(height: Spacing.lg),
            _recentExports(),
          ],
        ),
      ),
    );
  }

  Widget _topRow(AuthUser? user) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Good morning' : (hour < 18 ? 'Good afternoon' : 'Good evening');
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(greeting, style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: context.appColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  )),
              Row(
                children: [
                  Icon(Icons.graphic_eq_rounded, color: Theme.of(context).colorScheme.primary, size: 24),
                  const SizedBox(width: Spacing.xs),
                  Text('EchoBug', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                ],
              ),
            ],
          ),
        ),
        const ThemeToggleButton(),
        const SizedBox(width: Spacing.sm),
        GestureDetector(
          onTap: () => context.push(user == null ? Routes.login : Routes.editProfile),
          child: user != null
              ? UserAvatar(user: user, radius: 22)
              : CircleAvatar(
                  radius: 22,
                  backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: const Icon(Icons.person_outline),
                ),
        ),
      ],
    );
  }

  Widget _heroCard(HomeState home, List<BackgroundProfile> profiles, AppColors colors) {
    final file = home.file;
    return Container(
      padding: const EdgeInsets.all(Spacing.lg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.gradientStart, colors.gradientEnd],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -8,
            bottom: -6,
            child: Opacity(
              opacity: 0.35,
              child: EqualizerBars(active: true, height: 78, color: Colors.white),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                file == null ? 'SINGLE FILE' : file.name.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: .4,
                  color: Colors.white.withValues(alpha: .75),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                file == null ? 'Enhance a recording' : 'Ready to enhance',
                style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w700, color: Colors.white),
              ),
              const SizedBox(height: Spacing.md),
              if (file == null)
                FilledButton.icon(
                  onPressed: () => ref.read(homeControllerProvider.notifier).pickFile(),
                  style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: colors.primary),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Start'),
                )
              else
                _heroReadyControls(home, profiles),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroReadyControls(HomeState home, List<BackgroundProfile> profiles) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<String>(
          initialValue: home.profileId,
          decoration: const InputDecoration(
            filled: true,
            fillColor: Colors.white,
            labelText: 'Backdrop',
          ),
          items: [for (final pr in profiles) DropdownMenuItem(value: pr.id, child: Text(pr.name))],
          onChanged: (id) {
            if (id != null) ref.read(homeControllerProvider.notifier).selectProfile(id);
          },
        ),
        const SizedBox(height: Spacing.sm),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white54),
                ),
                onPressed: home.canApply && !_previewBusy ? () => _preview(home, _selected(home, profiles)) : null,
                icon: _previewBusy
                    ? const SizedBox(
                        height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.play_arrow_rounded),
                label: const Text('Preview'),
              ),
            ),
            const SizedBox(width: Spacing.sm),
            Expanded(
              flex: 2,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: context.appColors.primary),
                onPressed: home.canApply ? () => _apply(home, _selected(home, profiles)) : null,
                icon: const Icon(Icons.auto_fix_high_rounded),
                label: const Text('Apply & Export'),
              ),
            ),
          ],
        ),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: Colors.white),
          onPressed: () => ref.read(homeControllerProvider.notifier).pickFile(),
          child: const Text('Change file'),
        ),
      ],
    );
  }

  BackgroundProfile? _selected(HomeState home, List<BackgroundProfile> profiles) {
    for (final pr in profiles) {
      if (pr.id == home.profileId) return pr;
    }
    return null;
  }

  Future<void> _preview(HomeState home, BackgroundProfile? profile) async {
    if (home.file == null || profile == null) return;
    setState(() => _previewBusy = true);
    final result = await ref
        .read(generatePreviewUseCaseProvider)
        .call(home.file!, profile.copyWith(coverImagePath: _thumbnailPath));
    if (!mounted) return;
    setState(() => _previewBusy = false);
    await result.fold(
      (path) async {
        await _player.setFilePath(path);
        if (!mounted) return;
        setState(() {
          _playingId = null;
          _hasPreview = true;
        });
        await _player.play();
      },
      (failure) async =>
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failure.message))),
    );
  }

  void _apply(HomeState home, BackgroundProfile? profile) {
    if (home.file == null || profile == null) return;
    // One engine at a time, including a run still finishing in the background.
    if (anyEngineActive(ref)) {
      showAlreadyRunningMessage(context);
      return;
    }
    ref.read(singleApplyControllerProvider.notifier).start(
          ApplyArgs(source: home.file!, profile: profile.copyWith(coverImagePath: _thumbnailPath)),
        );
    context.push(Routes.processing);
  }

  Future<void> _pickThumbnail() async {
    final path = await ref.read(filePickServiceProvider).pickImagePath();
    if (path != null && mounted) setState(() => _thumbnailPath = path);
  }

  Widget _previewPlayer() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.sm),
        child: Row(
          children: [
            StreamBuilder<PlayerState>(
              stream: _player.playerStateStream,
              builder: (context, snap) {
                final playing = (snap.data?.playing ?? false) &&
                    snap.data?.processingState != ProcessingState.completed;
                return IconButton(
                  tooltip: playing ? 'Pause preview' : 'Play preview',
                  iconSize: 40,
                  icon: Icon(playing ? Icons.pause_circle : Icons.play_circle),
                  onPressed: () async {
                    if (playing) return _player.pause();
                    if (_player.processingState == ProcessingState.completed) {
                      await _player.seek(Duration.zero);
                    }
                    await _player.play();
                  },
                );
              },
            ),
            Expanded(
              child: AudioSeekBar(
                positionStream: _player.positionStream,
                durationStream: _player.durationStream,
                onSeek: _player.seek,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _runningJobBanner() {
    final batch = ref.watch(batchControllerProvider);
    final dataset = ref.watch(datasetBatchControllerProvider);
    final single = ref.watch(singleApplyControllerProvider).running;
    if (!single && !batch.running && !dataset.running) return const SizedBox.shrink();

    final label = single
        ? 'Processing your recording'
        : batch.running && dataset.running
        ? 'Batch and dataset jobs running'
        : batch.running
            ? 'Batch processing running'
            : 'Dataset processing running';
    final route = single ? Routes.processing : (batch.running ? Routes.batch : Routes.datasetBatch);

    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.md),
      child: Material(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => context.push(route),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm + 2),
            child: Row(
              children: [
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Theme.of(context).colorScheme.primary),
                ),
                const SizedBox(width: Spacing.sm),
                Expanded(
                  child: Text(label,
                      style: TextStyle(fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.primary)),
                ),
                Icon(Icons.arrow_forward_rounded, size: 18, color: Theme.of(context).colorScheme.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _quickActionsRow(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickActionCard(
            icon: Icons.layers_rounded,
            title: 'Batch',
            subtitle: 'Many files at once',
            onTap: () => context.push(Routes.batch),
          ),
        ),
        const SizedBox(width: Spacing.md),
        Expanded(
          child: _QuickActionCard(
            icon: Icons.folder_open_rounded,
            title: 'Dataset',
            subtitle: 'A whole folder',
            onTap: () => context.push(Routes.datasetBatch),
          ),
        ),
      ],
    );
  }

  Widget _activeBackdrop(HomeState home, List<BackgroundProfile> profiles) {
    if (profiles.isEmpty) return const SizedBox.shrink();
    final active = _selected(home, profiles) ?? profiles.first;
    final id = 'backdrop:${active.id}';
    final playing = _playingId == id;
    final musicPath = active.musicFilePath;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Active backdrop'),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Theme.of(context).cardTheme.color,
            border: Border.all(color: context.appColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(color: context.appColors.success, shape: BoxShape.circle),
              ),
              const SizedBox(width: Spacing.sm),
              Expanded(
                child: Text(active.name,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ),
              IconButton(
                tooltip: 'Preview',
                icon: Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: Theme.of(context).colorScheme.primary),
                style: IconButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest, shape: const CircleBorder()),
                onPressed: musicPath == null ? null : () => _togglePlay(id, musicPath),
              ),
              TextButton(
                onPressed: () => context.push(Routes.profiles),
                child: const Text('Change'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _recentExports() {
    final historyAsync = ref.watch(historyProvider);
    final recents = (historyAsync.valueOrNull ?? const <HistoryEntry>[])
        .where((h) => h.status == JobStatus.success)
        .take(4)
        .toList();
    if (recents.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Recent exports'),
        SizedBox(
          height: 168,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: recents.length,
            separatorBuilder: (_, _) => const SizedBox(width: Spacing.md),
            itemBuilder: (context, i) => _ExportCard(
              entry: recents[i],
              playing: _playingId == 'export:${recents[i].id}',
              onTogglePlay: () => _togglePlay('export:${recents[i].id}', recents[i].outputPath),
            ),
          ),
        ),
      ],
    );
  }

  Widget _sectionLabel(String text) => Padding(
        padding: const EdgeInsets.only(bottom: Spacing.sm, left: 2),
        child: Text(
          text.toUpperCase(),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: .6,
            color: context.appColors.textSecondary,
          ),
        ),
      );
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: Theme.of(context).cardTheme.color,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(Spacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: context.appColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: scheme.primary),
              ),
              const SizedBox(height: Spacing.sm),
              Row(
                children: [
                  Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16))),
                  Icon(Icons.arrow_forward_rounded, size: 18, color: context.appColors.textSecondary),
                ],
              ),
              Text(subtitle, style: TextStyle(fontSize: 12.5, color: context.appColors.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExportCard extends StatelessWidget {
  const _ExportCard({required this.entry, required this.playing, required this.onTogglePlay});

  final HistoryEntry entry;
  final bool playing;
  final VoidCallback onTogglePlay;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 216,
      padding: const EdgeInsets.all(Spacing.sm + 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Theme.of(context).cardTheme.color,
        border: Border.all(color: context.appColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EqualizerBars(active: playing, height: 38, barWidth: 3, color: context.appColors.success),
          const SizedBox(height: Spacing.sm),
          Text(
            p.basename(entry.outputPath),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: appMono(context, fontSize: 13),
          ),
          const SizedBox(height: Spacing.sm),
          Row(
            children: [
              IconButton(
                icon: Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.white, size: 20),
                constraints: const BoxConstraints.tightFor(width: 40, height: 40),
                padding: EdgeInsets.zero,
                style: IconButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary, shape: const CircleBorder()),
                onPressed: onTogglePlay,
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Share',
                icon: const Icon(Icons.ios_share_rounded, size: 18),
                constraints: const BoxConstraints.tightFor(width: 38, height: 38),
                padding: EdgeInsets.zero,
                style: IconButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest, shape: const CircleBorder()),
                onPressed: () => SharePlus.instance.share(ShareParams(files: [XFile(entry.outputPath)])),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
