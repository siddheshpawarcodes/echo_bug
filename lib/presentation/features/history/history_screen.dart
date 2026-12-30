import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path/path.dart' as p;

import '../../../core/di/repository_providers.dart';
import '../../../core/di/usecase_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/brand_widgets.dart';
import '../../../domain/entities/enums.dart';
import '../../../domain/entities/history_entry.dart';
import '../../router/app_router.dart';
import '../../shared/equalizer_bars.dart';
import '../../shared/saved_file.dart';
import '../../shared/theme_toggle_button.dart';
import '../processing/processing_queue_controller.dart';

/// Library — processing history as replayable exports, grouped by day, with
/// success/failure status (SRS §11.5).
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final _player = AudioPlayer();
  final _searchController = TextEditingController();
  String? _playingId;
  String _statusFilter = 'All';
  String _query = '';
  bool _selecting = false;
  final Set<String> _selectedIds = {};

  @override
  void dispose() {
    _player.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _togglePlay(HistoryEntry entry) async {
    if (_playingId == entry.id) {
      await _player.pause();
      setState(() => _playingId = null);
      return;
    }
    if (reportMissingFile(context, entry.outputPath)) return;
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
    final queued = ref.watch(processingQueueProvider).isNotEmpty;
    return Scaffold(
      appBar: AppBar(
        title: _selecting ? Text('${_selectedIds.length} selected') : const Text('Library'),
        leading: _selecting
            ? IconButton(
                tooltip: 'Cancel selection',
                icon: const Icon(Icons.close_rounded),
                onPressed: _exitSelection,
              )
            : null,
        actions: _selecting
            ? [
                IconButton(
                  tooltip: 'Delete selected',
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: _selectedIds.isEmpty ? null : () => _confirmBulkDelete(context, ref),
                ),
                const SizedBox(width: Spacing.xs),
              ]
            : [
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
          if (items.isEmpty && !queued) {
            return const Center(child: Text('No processing history yet.'));
          }
          final query = _query.trim().toLowerCase();
          final filtered = items.where((e) {
            if (_statusFilter == 'Success' && e.status != JobStatus.success) return false;
            if (_statusFilter == 'Failed' && e.status != JobStatus.failed) return false;
            if (query.isEmpty) return true;
            return p.basename(e.outputPath).toLowerCase().contains(query) ||
                e.profileName.toLowerCase().contains(query) ||
                (e.label?.toLowerCase().contains(query) ?? false);
          }).toList();
          final now = DateTime.now();
          final today = filtered.where((e) => _isSameDay(e.date, now)).toList();
          final earlier = filtered.where((e) => !_isSameDay(e.date, now)).toList();

          return ListView(
            padding: EdgeInsets.fromLTRB(
                Spacing.md, Spacing.md, Spacing.md, Spacing.lg + MediaQuery.paddingOf(context).bottom),
            children: [
              const _ProcessingSection(),
              _searchField(),
              const SizedBox(height: Spacing.sm),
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

  void _enterSelection(String id) => setState(() {
        _selecting = true;
        _selectedIds
          ..clear()
          ..add(id);
      });

  void _toggleSelection(String id) => setState(() {
        if (_selectedIds.contains(id)) {
          _selectedIds.remove(id);
          if (_selectedIds.isEmpty) _selecting = false;
        } else {
          _selectedIds.add(id);
        }
      });

  void _exitSelection() => setState(() {
        _selecting = false;
        _selectedIds.clear();
      });

  Future<void> _confirmBulkDelete(BuildContext context, WidgetRef ref) async {
    final count = _selectedIds.length;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete $count ${count == 1 ? 'entry' : 'entries'}?'),
        content: const Text('This removes the selected history entries. Exported files are not deleted.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok ?? false) {
      await ref.read(historyRepositoryProvider).removeMany(List.of(_selectedIds));
      _exitSelection();
    }
  }

  Widget _searchField() {
    return TextField(
      controller: _searchController,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search library',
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
            selecting: _selecting,
            selected: _selectedIds.contains(e.id),
            onSelectToggle: () => _toggleSelection(e.id),
            onLongPress: () => _enterSelection(e.id),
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
  const _LibraryTile({
    required this.entry,
    required this.playing,
    required this.onTogglePlay,
    required this.selecting,
    required this.selected,
    required this.onSelectToggle,
    required this.onLongPress,
  });

  final HistoryEntry entry;
  final bool playing;
  final VoidCallback onTogglePlay;
  final bool selecting;
  final bool selected;
  final VoidCallback onSelectToggle;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final success = entry.status == JobStatus.success;
    final statusColor = success ? context.appColors.success : Theme.of(context).colorScheme.error;
    final displayName = entry.label ?? p.basename(entry.outputPath);
    return GlassCard(
      margin: EdgeInsets.zero,
      rise: 6,
      onTap: selecting
          ? onSelectToggle
          : (success ? () => context.push(Routes.player, extra: entry.id) : null),
      onLongPress: selecting ? null : onLongPress,
      tint: selected ? Theme.of(context).colorScheme.primary : null,
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: Spacing.sm),
      child: Row(
          children: [
            if (selecting)
              Padding(
                padding: const EdgeInsets.only(right: Spacing.sm),
                child: Checkbox(value: selected, onChanged: (_) => onSelectToggle()),
              )
            else
              IconButton(
                icon: Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Theme.of(context).colorScheme.onPrimary, size: 20),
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
                    displayName,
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
            if (!selecting) ...[
              // Narrow screens keep these in the More menu so the name has room.
              if (success && !_narrow(context)) ...[
                IconButton(
                  tooltip: 'Share',
                  icon: const Icon(Icons.ios_share_rounded, size: 17),
                  constraints: const BoxConstraints.tightFor(width: 34, height: 34),
                  padding: EdgeInsets.zero,
                  style: IconButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                      shape: const CircleBorder()),
                  onPressed: () => shareSavedFile(context, entry.outputPath),
                ),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: 'Open',
                  icon: const Icon(Icons.open_in_new_rounded, size: 17),
                  constraints: const BoxConstraints.tightFor(width: 34, height: 34),
                  padding: EdgeInsets.zero,
                  style: IconButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                      shape: const CircleBorder()),
                  onPressed: () => _open(context, ref),
                ),
                const SizedBox(width: 4),
              ],
              IconButton(
                tooltip: 'More',
                icon: const Icon(Icons.more_vert_rounded, size: 18),
                constraints: const BoxConstraints.tightFor(width: 34, height: 34),
                padding: EdgeInsets.zero,
                style: IconButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                    shape: const CircleBorder()),
                onPressed: () => _openMenu(context, ref),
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

  bool _narrow(BuildContext context) => MediaQuery.sizeOf(context).width < 380;

  void _openMenu(BuildContext context, WidgetRef ref) {
    final extras = entry.status == JobStatus.success && _narrow(context);
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            if (extras) ...[
              ListTile(
                leading: const Icon(Icons.ios_share_rounded),
                title: const Text('Share'),
                onTap: () {
                  Navigator.pop(ctx);
                  shareSavedFile(context, entry.outputPath);
                },
              ),
              ListTile(
                leading: const Icon(Icons.open_in_new_rounded),
                title: const Text('Open'),
                onTap: () {
                  Navigator.pop(ctx);
                  _open(context, ref);
                },
              ),
            ],
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Rename'),
              onTap: () {
                Navigator.pop(ctx);
                _rename(context, ref);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded),
              title: const Text('Delete'),
              onTap: () async {
                Navigator.pop(ctx);
                final confirmed = await _confirmDelete(context);
                if (confirmed ?? false) {
                  await ref.read(historyRepositoryProvider).remove(entry.id);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _rename(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController(text: entry.label ?? p.basename(entry.outputPath));
    final newLabel = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rename entry'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, controller.text), child: const Text('Save')),
        ],
      ),
    );
    controller.dispose();
    if (newLabel == null) return;
    final trimmed = newLabel.trim();
    await ref.read(historyRepositoryProvider).rename(entry.id, trimmed.isEmpty ? null : trimmed);
  }

  Future<bool?> _confirmDelete(BuildContext context) => showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Delete entry?'),
          content: const Text('This removes the history entry. The exported file is not deleted.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
          ],
        ),
      );
}

/// Live "Processing" section pinned above the persisted history. Shows each
/// in-progress / queued background edit with its stage, progress, and a cancel
/// control. Collapses to nothing when the queue is empty; finished edits drop
/// out and reappear below as ordinary history entries.
class _ProcessingSection extends ConsumerWidget {
  const _ProcessingSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.watch(processingQueueProvider);
    if (queue.isEmpty) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    return Container(
      color: scheme.surfaceContainerHigh,
      padding: const EdgeInsets.only(top: Spacing.sm, bottom: Spacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.xs, Spacing.md, Spacing.xs),
            child: Text(
              'Processing (${queue.count})',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(color: scheme.primary),
            ),
          ),
          for (final job in queue.jobs) _QueuedJobTile(job: job),
        ],
      ),
    );
  }
}

class _QueuedJobTile extends ConsumerWidget {
  const _QueuedJobTile({required this.job});

  final QueuedJob job;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final running = job.isRunning;
    final subtitle = running ? job.stage.label : 'Queued';
    return ListTile(
      dense: true,
      leading: SizedBox(
        height: 22,
        width: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          value: running && job.progress > 0 ? job.progress : null,
        ),
      ),
      title: Text(job.source.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        running ? '$subtitle · ${(job.progress * 100).round()}%' : subtitle,
      ),
      trailing: IconButton(
        icon: const Icon(Icons.close),
        tooltip: 'Cancel',
        onPressed: () => ref.read(processingQueueProvider.notifier).cancel(job.id),
      ),
    );
  }
}
