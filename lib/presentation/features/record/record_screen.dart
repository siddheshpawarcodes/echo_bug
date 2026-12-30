import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';

import '../../../core/di/repository_providers.dart';
import '../../../core/di/usecase_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/background_profile.dart';
import '../../router/app_router.dart';
import '../../shared/audio_seek_bar.dart';
import '../../shared/equalizer_bars.dart';
import '../../shared/navigation/navigation_dialogs.dart';
import '../../shared/navigation/processing_status.dart';
import '../processing/processing_queue_controller.dart';
import '../processing/single_apply_controller.dart';
import 'record_controller.dart';
import 'record_state.dart';

/// Record — capture voice from the mic, then instantly hear it run through
/// the selected Backdrop before exporting (SRS: new tab, see design gap
/// "recording" review).
class RecordScreen extends ConsumerStatefulWidget {
  const RecordScreen({super.key});

  @override
  ConsumerState<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends ConsumerState<RecordScreen> {
  final _player = AudioPlayer();
  bool _playing = false;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _togglePreviewPlayback(String path) async {
    if (_playing) {
      await _player.pause();
      setState(() => _playing = false);
      return;
    }
    await _player.setFilePath(path);
    setState(() => _playing = true);
    unawaited(_player.play());
    _player.playerStateStream.firstWhere((s) => s.processingState == ProcessingState.completed).then((_) {
      if (mounted) setState(() => _playing = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(recordControllerProvider);
    final profilesAsync = ref.watch(profilesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Record')),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
              Spacing.md, Spacing.md, Spacing.md, Spacing.xl + MediaQuery.paddingOf(context).bottom),
          children: [
            profilesAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: Spacing.lg),
                child: LinearProgressIndicator(),
              ),
              error: (e, _) => Text('Could not load backdrops: $e'),
              data: (profiles) => _content(context, state, profiles),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, RecordState state, List<BackgroundProfile> profiles) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _backdropSelector(state, profiles),
        const SizedBox(height: Spacing.lg),
        switch (state.phase) {
          RecordPhase.idle => _idle(state),
          RecordPhase.recording || RecordPhase.paused => _recording(state),
          RecordPhase.rendering => _rendering(),
          RecordPhase.ready => _ready(state),
          RecordPhase.error => _error(state),
        },
      ],
    );
  }

  Widget _backdropSelector(RecordState state, List<BackgroundProfile> profiles) {
    final selected = _selectedProfile(state);
    // A finished take can move to another backdrop if its own was deleted.
    final editable = state.phase == RecordPhase.idle ||
        state.phase == RecordPhase.error ||
        (state.phase == RecordPhase.ready && selected == null);
    return DropdownButtonFormField<String>(
      initialValue: selected?.id,
      decoration: const InputDecoration(labelText: 'Backdrop'),
      items: [for (final pr in profiles) DropdownMenuItem(value: pr.id, child: Text(pr.name))],
      onChanged: editable
          ? (id) {
              if (id != null) ref.read(recordControllerProvider.notifier).selectProfile(id);
            }
          : null,
    );
  }

  Widget _idle(RecordState state) {
    final hasBackdrop = _selectedProfile(state) != null;
    return Column(
      children: [
        const SizedBox(height: Spacing.xl),
        Text(
          hasBackdrop ? 'Ready when you are' : 'Choose a Backdrop, then start recording',
          style: TextStyle(color: context.appColors.textSecondary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: Spacing.lg),
        _recordButton(
          icon: Icons.mic_rounded,
          onPressed: state.canStart && hasBackdrop ? () => ref.read(recordControllerProvider.notifier).startRecording() : null,
        ),
      ],
    );
  }

  Widget _recording(RecordState state) {
    final paused = state.isPaused;
    return Column(
      children: [
        Text(
          _formatElapsed(state.elapsed),
          style: appMono(context, fontSize: 40).copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: Spacing.md),
        EqualizerBars(active: !paused, height: 48, color: context.appColors.primary),
        const SizedBox(height: Spacing.xl),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton.filledTonal(
              iconSize: 32,
              icon: Icon(paused ? Icons.play_arrow_rounded : Icons.pause_rounded),
              onPressed: () => paused
                  ? ref.read(recordControllerProvider.notifier).resume()
                  : ref.read(recordControllerProvider.notifier).pause(),
            ),
            const SizedBox(width: Spacing.lg),
            _recordButton(
              icon: Icons.stop_rounded,
              onPressed: () => ref.read(recordControllerProvider.notifier).stop(),
            ),
          ],
        ),
      ],
    );
  }

  Widget _rendering() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.xl),
      child: Column(
        children: const [
          CircularProgressIndicator(),
          SizedBox(height: Spacing.md),
          Text('Processing preview…'),
        ],
      ),
    );
  }

  Widget _ready(RecordState state) {
    final path = state.previewPath;
    final canUse = state.canUse && _selectedProfile(state) != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: IconButton.filled(
            iconSize: 40,
            icon: Icon(_playing ? Icons.pause_rounded : Icons.play_arrow_rounded),
            onPressed: path == null ? null : () => _togglePreviewPlayback(path),
          ),
        ),
        AudioSeekBar(
          positionStream: _player.positionStream,
          durationStream: _player.durationStream,
          onSeek: _player.seek,
        ),
        const SizedBox(height: Spacing.sm),
        Text('Preview with the selected Backdrop applied', textAlign: TextAlign.center),
        const SizedBox(height: Spacing.xl),
        FilledButton.icon(
          onPressed: canUse ? () => _useRecording(state) : null,
          icon: const Icon(Icons.auto_fix_high_rounded),
          label: const Text('Use this'),
        ),
        const SizedBox(height: Spacing.sm),
        OutlinedButton.icon(
          onPressed: canUse ? () => _processInBackground(state) : null,
          icon: const Icon(Icons.queue_rounded),
          label: const Text('Process in background'),
        ),
        const SizedBox(height: Spacing.sm),
        OutlinedButton.icon(
          onPressed: _confirmDelete,
          icon: const Icon(Icons.mic_rounded),
          label: const Text('Re-record'),
        ),
      ],
    );
  }

  Widget _error(RecordState state) {
    return Column(
      children: [
        const SizedBox(height: Spacing.lg),
        Icon(Icons.mic_off_rounded, size: 48, color: context.appColors.textSecondary),
        const SizedBox(height: Spacing.md),
        Text(
          state.errorMessage ?? 'Something went wrong.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: Spacing.lg),
        if (state.micPermanentlyDenied)
          FilledButton(
            onPressed: () => ref.read(microphonePermissionServiceProvider).openSettings(),
            child: const Text('Open Settings'),
          )
        else
          // With a take on hand, retrying must not delete it.
          FilledButton(
            onPressed: () {
              final controller = ref.read(recordControllerProvider.notifier);
              state.recordedFile == null ? controller.reRecord() : controller.retryPreview();
            },
            child: const Text('Try again'),
          ),
        if (state.recordedFile != null)
          TextButton(onPressed: _confirmDelete, child: const Text('Discard')),
      ],
    );
  }

  Widget _recordButton({required IconData icon, required VoidCallback? onPressed}) {
    return SizedBox(
      width: 84,
      height: 84,
      child: IconButton.filled(
        iconSize: 36,
        style: IconButton.styleFrom(shape: const CircleBorder()),
        icon: Icon(icon),
        onPressed: onPressed,
      ),
    );
  }

  BackgroundProfile? _selectedProfile(RecordState state) {
    final profiles = ref.read(profilesProvider).valueOrNull ?? const <BackgroundProfile>[];
    return profiles.where((p) => p.id == state.profileId).firstOrNull;
  }

  void _useRecording(RecordState state) {
    final file = state.recordedFile;
    final profile = _selectedProfile(state);
    if (file == null || profile == null) return;
    if (anyEngineActive(ref)) {
      showAlreadyRunningMessage(context);
      return;
    }
    ref.read(singleApplyControllerProvider.notifier).start(ApplyArgs(source: file, profile: profile));
    _release();
    context.push(Routes.processing);
  }

  /// Queues the take and frees the screen so the user can record again.
  void _processInBackground(RecordState state) {
    final file = state.recordedFile;
    final profile = _selectedProfile(state);
    if (file == null || profile == null) return;
    if (otherEngineActive(ref, excluding: ProcessingEngine.batchQueue)) {
      showAlreadyRunningMessage(context);
      return;
    }
    ref.read(processingQueueProvider.notifier).enqueue(file, profile);
    _release();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Added "${profile.name}" edit to the background queue.')),
    );
  }

  Future<void> _confirmDelete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this recording?'),
        content: const Text('It can\'t be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    _player.stop();
    setState(() => _playing = false);
    ref.read(recordControllerProvider.notifier).reRecord();
  }

  void _release() {
    _player.stop();
    setState(() => _playing = false);
    ref.read(recordControllerProvider.notifier).handOff();
  }

  String _formatElapsed(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}
