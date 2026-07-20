import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

import '../../../core/di/repository_providers.dart';
import '../../../core/di/usecase_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/enums.dart';
import '../../../domain/entities/history_entry.dart';
import '../../shared/equalizer_bars.dart';
import '../../shared/theme_toggle_button.dart';

/// Library — processing history as replayable exports, grouped by day, with
/// success/failure status (SRS §11.5).
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final _player = AudioPlayer();
  String? _playingId;
  String _statusFilter = 'All';

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _togglePlay(HistoryEntry entry) async {
    if (_playingId == entry.id) {
      await _player.pause();
      setState(() => _playingId = null);
      return;
    }
    await _player.setFilePath(entry.outputPath);
    setState(() => _playingId = entry.id);
    await _player.play();
    _player.playerStateStream.firstWhere((s) => s.processingState == ProcessingState.completed).then((_) {
      if (mounted && _playingId == entry.id) setState(() => _playingId = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(historyProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Library'),
        actions: [
          historyAsync.maybeWhen(
            data: (items) => items.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    tooltip: 'Clear history',
                    icon: const Icon(Icons.delete_sweep_outlined),
                    onPressed: () => _confirmClear(context, ref),
                  ),
            orElse: () => const SizedBox.shrink(),
          ),
          const ThemeToggleButton(),
          const SizedBox(width: Spacing.xs),
        ],
      ),
      body: historyAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load history: $e')),
        data: (items) {
          if (items.isEmpty) {
            return const Center(child: Text('No processing history yet.'));
          }
          final filtered = items.where((e) {
            if (_statusFilter == 'Success') return e.status == JobStatus.success;
            if (_statusFilter == 'Failed') return e.status == JobStatus.failed;
            return true;
          }).toList();
          final now = DateTime.now();
          final today = filtered.where((e) => _isSameDay(e.date, now)).toList();
          final earlier = filtered.where((e) => !_isSameDay(e.date, now)).toList();

          return ListView(
            // Extra bottom clearance (matches Backdrops' own FAB clearance)
            // so the last card isn't covered by the shell's center RecordFab.
            padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.md, Spacing.md, 100),
            children: [
              _statusChips(),
              const SizedBox(height: Spacing.md),
              if (today.isEmpty && earlier.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: Spacing.xl),
                  child: Center(child: Text('No entries match this filter.')),
                ),
              if (today.isNotEmpty) ..._section('Today', today),
              if (earlier.isNotEmpty) ..._section('Earlier', earlier),
            ],
          );
        },
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  Widget _statusChips() {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: 3,
        separatorBuilder: (_, _) => const SizedBox(width: Spacing.sm),
        itemBuilder: (context, i) {
          final label = ['All', 'Success', 'Failed'][i];
          return ChoiceChip(
            label: Text(label),
            selected: _statusFilter == label,
            onSelected: (_) => setState(() => _statusFilter = label),
          );
        },
      ),
    );
  }

  List<Widget> _section(String title, List<HistoryEntry> items) => [
        Padding(
          padding: const EdgeInsets.only(bottom: Spacing.sm, left: 2),
          child: Text(
            title.toUpperCase(),
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: .6, color: context.appColors.textSecondary),
          ),
        ),
        for (final e in items) ...[
          _LibraryTile(
            entry: e,
            playing: _playingId == e.id,
            onTogglePlay: () => _togglePlay(e),
          ),
          const SizedBox(height: Spacing.sm),
        ],
        const SizedBox(height: Spacing.sm),
      ];

  Future<void> _confirmClear(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear history?'),
        content: const Text('This removes all history entries. Exported files are not deleted.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Clear')),
        ],
      ),
    );
    if (ok ?? false) await ref.read(historyRepositoryProvider).clear();
  }
}

class _LibraryTile extends ConsumerWidget {
  const _LibraryTile({required this.entry, required this.playing, required this.onTogglePlay});

  final HistoryEntry entry;
  final bool playing;
  final VoidCallback onTogglePlay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final success = entry.status == JobStatus.success;
    final statusColor = success ? context.appColors.success : Theme.of(context).colorScheme.error;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm + 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Theme.of(context).cardTheme.color,
        border: Border.all(color: context.appColors.border),
      ),
      child: Row(
        children: [
          IconButton(
            icon: Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.white, size: 20),
            constraints: const BoxConstraints.tightFor(width: 40, height: 40),
            padding: EdgeInsets.zero,
            style: IconButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary, shape: const CircleBorder()),
            onPressed: success ? onTogglePlay : null,
          ),
          const SizedBox(width: Spacing.sm),
          SizedBox(
            width: 36,
            height: 32,
            child: EqualizerBars(active: playing, barCount: 9, height: 32, barWidth: 3, gap: 1, color: statusColor),
          ),
          const SizedBox(width: Spacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.basename(entry.outputPath),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: appMono(context, fontSize: 13),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: .16),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        success ? 'Done' : 'Failed',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: statusColor),
                      ),
                    ),
                    const SizedBox(width: Spacing.sm),
                    Expanded(
                      child: Text(
                        '${entry.profileName} · ${entry.processingTime.inSeconds}s',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: appMono(context, fontSize: 12, color: context.appColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (success) ...[
            IconButton(
              tooltip: 'Share',
              icon: const Icon(Icons.ios_share_rounded, size: 17),
              constraints: const BoxConstraints.tightFor(width: 34, height: 34),
              padding: EdgeInsets.zero,
              style: IconButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest, shape: const CircleBorder()),
              onPressed: () => SharePlus.instance.share(ShareParams(files: [XFile(entry.outputPath)])),
            ),
            const SizedBox(width: 4),
            IconButton(
              tooltip: 'Open',
              icon: const Icon(Icons.open_in_new_rounded, size: 17),
              constraints: const BoxConstraints.tightFor(width: 34, height: 34),
              padding: EdgeInsets.zero,
              style: IconButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest, shape: const CircleBorder()),
              onPressed: () => _open(context, ref),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final result = await ref.read(openFileServiceProvider).open(entry.outputPath);
    if (context.mounted && result.isErr) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the file. It may have been moved.')),
      );
    }
  }
}
