import '../../../domain/entities/audio_file_ref.dart';

/// Phase of the Record tab's single linear flow: pick a Backdrop, capture
/// audio, then preview the processed result before exporting.
enum RecordPhase {
  idle,
  recording,
  paused,
  rendering, // generating the post-stop preview
  ready, // preview rendered, awaiting Use this / Re-record / Discard
  error,
}

/// UI state for the Record screen.
class RecordState {
  const RecordState({
    this.phase = RecordPhase.idle,
    this.profileId,
    this.elapsed = Duration.zero,
    this.recordedFile,
    this.previewPath,
    this.errorMessage,
    this.micPermanentlyDenied = false,
  });

  final RecordPhase phase;

  /// Selected Backdrop profile id (null until chosen).
  final String? profileId;

  /// Live elapsed recording time, ticked by the controller.
  final Duration elapsed;

  /// The finished capture, set once `stop()` returns.
  final AudioFileRef? recordedFile;

  /// Temp path of the rendered post-stop preview, once available.
  final String? previewPath;

  /// Set when rendering the preview or starting the recorder fails.
  final String? errorMessage;

  /// True once the OS has permanently denied mic access — only an "Open
  /// Settings" action can recover from this.
  final bool micPermanentlyDenied;

  bool get isRecording => phase == RecordPhase.recording;
  bool get isPaused => phase == RecordPhase.paused;
  bool get canStart => phase == RecordPhase.idle && profileId != null;
  bool get canUse => phase == RecordPhase.ready && recordedFile != null && profileId != null;

  RecordState copyWith({
    RecordPhase? phase,
    String? profileId,
    Duration? elapsed,
    AudioFileRef? recordedFile,
    String? previewPath,
    String? errorMessage,
    bool? micPermanentlyDenied,
  }) =>
      RecordState(
        phase: phase ?? this.phase,
        profileId: profileId ?? this.profileId,
        elapsed: elapsed ?? this.elapsed,
        recordedFile: recordedFile ?? this.recordedFile,
        previewPath: previewPath ?? this.previewPath,
        errorMessage: errorMessage,
        micPermanentlyDenied: micPermanentlyDenied ?? this.micPermanentlyDenied,
      );

  /// Back to a clean slate, keeping the selected Backdrop.
  RecordState reset() => RecordState(profileId: profileId);
}
