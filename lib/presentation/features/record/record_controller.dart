import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/repository_providers.dart';
import '../../../core/di/usecase_providers.dart';
import '../../../domain/entities/audio_file_ref.dart';
import 'record_state.dart';

final recordControllerProvider =
    NotifierProvider<RecordController, RecordState>(RecordController.new);

/// Drives the Record tab: mic permission, capture (start/pause/resume/stop),
/// then an automatic post-stop preview render reusing the same
/// [GeneratePreviewUseCase] the Wizard and Home use for picked files. Kept
/// alive so a run isn't lost if the user briefly checks another tab.
class RecordController extends Notifier<RecordState> {
  Timer? _ticker;
  final Stopwatch _stopwatch = Stopwatch();

  @override
  RecordState build() {
    ref.onDispose(() => _ticker?.cancel());
    return const RecordState();
  }

  void selectProfile(String id) => state = state.copyWith(profileId: id);

  Future<void> startRecording() async {
    if (!state.canStart) return;

    final permission = ref.read(microphonePermissionServiceProvider);
    var granted = await permission.isGranted();
    if (!granted) granted = await permission.request();
    if (!granted) {
      final permanent = await permission.isPermanentlyDenied();
      state = state.copyWith(
        phase: RecordPhase.error,
        micPermanentlyDenied: permanent,
        errorMessage: 'Microphone access is required to record.',
      );
      return;
    }

    try {
      await ref.read(audioRecorderProvider).start();
    } catch (e) {
      state = state.copyWith(phase: RecordPhase.error, errorMessage: 'Could not start recording: $e');
      return;
    }

    _stopwatch
      ..reset()
      ..start();
    _startTicker();
    state = state.copyWith(phase: RecordPhase.recording, elapsed: Duration.zero, errorMessage: null);
  }

  Future<void> pause() async {
    if (!state.isRecording) return;
    await ref.read(audioRecorderProvider).pause();
    _stopwatch.stop();
    _ticker?.cancel();
    state = state.copyWith(phase: RecordPhase.paused);
  }

  Future<void> resume() async {
    if (!state.isPaused) return;
    await ref.read(audioRecorderProvider).resume();
    _stopwatch.start();
    _startTicker();
    state = state.copyWith(phase: RecordPhase.recording);
  }

  /// Stops capture and immediately renders a Backdrop-processed preview of
  /// the result, mirroring the Wizard's calibration preview.
  Future<void> stop() async {
    if (!state.isRecording && !state.isPaused) return;
    _stopwatch.stop();
    _ticker?.cancel();

    final file = await ref.read(audioRecorderProvider).stop();
    if (file == null) {
      state = state.reset();
      return;
    }

    state = state.copyWith(phase: RecordPhase.rendering, recordedFile: file);
    await _renderPreview(file);
  }

  Future<void> _renderPreview(AudioFileRef file) async {
    final profileId = state.profileId;
    final profiles = await ref.read(profilesProvider.future);
    final profile = profiles.where((p) => p.id == profileId).firstOrNull;
    if (profile == null) {
      state = state.copyWith(phase: RecordPhase.error, errorMessage: 'Select a Backdrop first.');
      return;
    }

    final result = await ref.read(generatePreviewUseCaseProvider).call(file, profile);
    result.fold(
      (path) => state = state.copyWith(phase: RecordPhase.ready, previewPath: path),
      (failure) => state = state.copyWith(phase: RecordPhase.error, errorMessage: failure.message),
    );
  }

  /// Renders the preview again from the take that failed to render.
  Future<void> retryPreview() async {
    final file = state.recordedFile;
    if (state.phase != RecordPhase.error || file == null) return;
    state = state.copyWith(phase: RecordPhase.rendering);
    await _renderPreview(file);
  }

  /// Discards the current capture/preview and returns to idle, keeping the
  /// selected Backdrop so the user can record again right away.
  Future<void> reRecord() async {
    await _cleanupTempFiles();
    state = state.reset();
  }

  /// Returns to idle after the take was handed to a processing run: the
  /// recording must stay on disk, only the preview render is deleted.
  Future<void> handOff() async {
    final preview = state.previewPath;
    state = state.reset();
    if (preview == null) return;
    final f = File(preview);
    if (await f.exists()) await f.delete();
  }

  Future<void> _cleanupTempFiles() async {
    for (final path in [state.recordedFile?.path, state.previewPath]) {
      if (path == null) continue;
      final f = File(path);
      if (await f.exists()) await f.delete();
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(
      const Duration(milliseconds: 200),
      (_) => state = state.copyWith(elapsed: _stopwatch.elapsed),
    );
  }
}
