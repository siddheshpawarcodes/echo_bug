import '../entities/audio_file_ref.dart';

/// The microphone-capture seam for the Record tab. The domain depends only on
/// this; a `record`-package backend implements it in the services layer —
/// mirrors [AudioProcessorPort]'s role for the FFmpeg engine.
///
/// Permission is handled separately (`MicrophonePermissionService`, mirroring
/// `StoragePermissionService`) so the caller can show a blocking
/// explanation/Settings deep-link on denial before ever touching this port.
abstract interface class AudioRecorderPort {
  /// Starts capturing to a fresh temp file. Throws if already recording.
  Future<void> start();

  /// Pauses an in-progress capture.
  Future<void> pause();

  /// Resumes a paused capture.
  Future<void> resume();

  /// Stops capture and returns the finished recording as an [AudioFileRef].
  /// Returns `null` if nothing was captured (e.g. stopped instantly).
  Future<AudioFileRef?> stop();

  /// Stops capture (if any) and deletes the temp file without returning it.
  Future<void> cancel();

  /// Live input level in dBFS, roughly -45 (silence) to 0 (peak). Emits only
  /// while recording; not consumed by the V1 UI (which uses a decorative
  /// waveform instead) but kept for a future real level-meter.
  Stream<double> get amplitudeStream;
}
