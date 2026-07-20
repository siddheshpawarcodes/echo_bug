import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../domain/entities/audio_file_ref.dart';
import '../../domain/ports/audio_recorder_port.dart';

/// [AudioRecorderPort] backed by the `record` package. Captures to a fresh
/// temp file per session (same temp-dir convention as
/// `FileSystemService.previewPath` — the recording is transient input to the
/// existing preview/export pipeline, not itself a persisted artifact).
class RecordAudioRecorder implements AudioRecorderPort {
  final _recorder = AudioRecorder();
  String? _currentPath;

  static const _encoder = AudioEncoder.aacLc;
  static const _extension = 'm4a';

  @override
  Future<void> start() async {
    final tmp = await getTemporaryDirectory();
    final path = p.join(tmp.path, 'echobug_recording_${DateTime.now().microsecondsSinceEpoch}.$_extension');
    await _recorder.start(const RecordConfig(encoder: _encoder), path: path);
    _currentPath = path;
  }

  @override
  Future<void> pause() => _recorder.pause();

  @override
  Future<void> resume() => _recorder.resume();

  @override
  Future<AudioFileRef?> stop() async {
    final path = await _recorder.stop();
    _currentPath = null;
    if (path == null) return null;

    final file = File(path);
    if (!await file.exists()) return null;
    final size = await file.length();
    if (size <= 0) return null;

    return AudioFileRef(
      path: path,
      name: p.basename(path),
      ext: _extension,
      sizeBytes: size,
    );
  }

  @override
  Future<void> cancel() async {
    await _recorder.cancel();
    final path = _currentPath;
    _currentPath = null;
    if (path != null) {
      final file = File(path);
      if (await file.exists()) await file.delete();
    }
  }

  @override
  Stream<double> get amplitudeStream =>
      _recorder.onAmplitudeChanged(const Duration(milliseconds: 200)).map((a) => a.current);
}
