import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../core/constants/app_constants.dart';
import '../../../core/di/usecase_providers.dart';
import '../../../domain/entities/audio_file_ref.dart';
import '../../../domain/entities/background_profile.dart';
import '../../../domain/entities/batch_progress.dart';
import 'batch_state.dart';

final batchControllerProvider = NotifierProvider<BatchController, BatchState>(
  BatchController.new,
);

/// Drives the Batch screen: collects up to [AppConstants.maxBatchFiles] files
/// and one profile, then runs [ProcessBatchUseCase] and surfaces live
/// progress. Kept alive (a plain [Notifier], not `.autoDispose`) so a run
/// started here keeps going if the user switches tabs before it finishes —
/// the completion notification fires regardless of which screen is visible.
class BatchController extends Notifier<BatchState> {
  StreamSubscription<BatchProgress>? _sub;

  @override
  BatchState build() {
    ref.onDispose(() => _sub?.cancel());
    return const BatchState();
  }

  Future<void> addFiles() async {
    final paths = await ref.read(filePickServiceProvider).pickAudioPaths();
    if (paths.isEmpty) return;
    final existing = state.files.map((f) => f.path).toSet();
    final added = <AudioFileRef>[
      for (final path in paths)
        if (!existing.contains(path))
          AudioFileRef(
            path: path,
            name: p.basename(path),
            ext: p.extension(path).replaceFirst('.', '').toLowerCase(),
          ),
    ];
    final room = AppConstants.maxBatchFiles - state.files.length;
    state = state.copyWith(files: [...state.files, ...added.take(room)]);
  }

  void removeFileAt(int index) {
    final files = List.of(state.files)..removeAt(index);
    state = state.copyWith(files: files);
  }

  void selectProfile(String id) => state = state.copyWith(profileId: id);

  Future<void> pickThumbnail() async {
    final path = await ref.read(filePickServiceProvider).pickImagePath();
    if (path != null) state = state.copyWith(thumbnailPath: path);
  }

  void clearThumbnail() => state = state.clearedThumbnail();

  void start(BackgroundProfile profile) {
    _sub?.cancel();
    state = state.copyWith(running: true, progress: null);
    unawaited(ref.read(notificationServiceProvider).requestPermission());

    final files = List.of(state.files);
    final stream = ref.read(processBatchUseCaseProvider).call(files, profile.copyWith(coverImagePath: state.thumbnailPath));
    _sub = stream.listen(
      (progress) => state = state.copyWith(progress: progress),
      onDone: () {
        state = state.copyWith(running: false);
        _notifyResult();
      },
    );
  }

  void _notifyResult() {
    final pr = state.progress;
    if (pr == null) return;
    final body = pr.failureCount == 0
        ? '${pr.successCount} file${pr.successCount == 1 ? '' : 's'} processed successfully.'
        : '${pr.successCount} succeeded, ${pr.failureCount} failed.';
    unawaited(ref.read(notificationServiceProvider).notifyJobResult(
          id: 'batch'.hashCode,
          title: 'Batch processing complete',
          body: body,
        ));
  }

  /// Clears the run state (keeps the selected files/profile) so the summary
  /// can be dismissed and another run configured.
  void reset() {
    _sub?.cancel();
    state = state.clearedRun();
  }
}
