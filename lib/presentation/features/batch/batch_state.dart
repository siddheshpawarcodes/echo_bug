import '../../../domain/entities/audio_file_ref.dart';
import '../../../domain/entities/batch_progress.dart';

/// UI state for the Batch screen.
///
/// Holds the user's setup inputs (files, profile) plus the live run state.
/// The backing controller is kept alive, so a run started here keeps going —
/// and its outcome is still recorded — even if the user navigates to another
/// tab before it finishes.
class BatchState {
  const BatchState({
    this.files = const [],
    this.profileId,
    this.running = false,
    this.progress,
  });

  final List<AudioFileRef> files;
  final String? profileId;
  final bool running;
  final BatchProgress? progress;

  bool get canStart => !running && files.isNotEmpty && profileId != null;

  BatchState copyWith({
    List<AudioFileRef>? files,
    String? profileId,
    bool? running,
    BatchProgress? progress,
  }) =>
      BatchState(
        files: files ?? this.files,
        profileId: profileId ?? this.profileId,
        running: running ?? this.running,
        progress: progress ?? this.progress,
      );

  /// Resets only the run state, preserving the selected files and profile.
  BatchState clearedRun() => BatchState(files: files, profileId: profileId);
}
