import 'dart:async';

import 'package:echobug/core/di/usecase_providers.dart';
import 'package:echobug/core/result/result.dart';
import 'package:echobug/domain/entities/app_settings.dart';
import 'package:echobug/domain/entities/audio_file_ref.dart';
import 'package:echobug/domain/entities/background_profile.dart';
import 'package:echobug/domain/entities/enums.dart';
import 'package:echobug/domain/entities/process_request.dart';
import 'package:echobug/domain/ports/audio_processor_port.dart';
import 'package:echobug/domain/ports/file_system_port.dart';
import 'package:echobug/domain/repositories/history_repository.dart';
import 'package:echobug/domain/repositories/settings_repository.dart';
import 'package:echobug/domain/usecases/apply_profile_usecase.dart';
import 'package:echobug/presentation/features/processing/single_apply_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Reports one progress event, then goes silent like a stuck FFmpeg session.
class _StuckProcessor extends Fake implements AudioProcessorPort {
  String? cancelled;

  @override
  Stream<ProcessingProgress> process(ProcessRequest request) =>
      (StreamController<ProcessingProgress>()
            ..add(const ProcessingProgress(stage: JobStage.ducking, progress: 0.6)))
          .stream;

  @override
  Future<void> cancel(String jobId) async => cancelled = jobId;
}

class _Fs extends Fake implements FileSystemPort {
  @override
  Future<bool> exists(String path) async => true;
  @override
  Future<Result<String>> resolveOutputPath(
          {required AudioFileRef source, String? preferredDir}) async =>
      const Result.ok('/out/a.wav');
}

class _Settings extends Fake implements SettingsRepository {
  @override
  Future<AppSettings> get() async => const AppSettings();
}

class _History extends Fake implements HistoryRepository {}

void main() {
  test('cancel finishes even when the engine never answers', () async {
    final processor = _StuckProcessor();
    final container = ProviderContainer(overrides: [
      audioProcessorProvider.overrideWithValue(processor),
      applyProfileUseCaseProvider.overrideWithValue(ApplyProfileUseCase(
        processor: processor,
        fileSystem: _Fs(),
        settings: _Settings(),
        history: _History(),
        idGenerator: () => 'job',
      )),
    ]);
    addTearDown(container.dispose);
    final controller = container.read(singleApplyControllerProvider.notifier);

    controller.start(ApplyArgs(
      source: const AudioFileRef(path: '/in/a.wav', name: 'a.wav', ext: 'wav'),
      profile: BackgroundProfile(
          id: 'p', name: 'p', createdDate: DateTime(2026), modifiedDate: DateTime(2026)),
    ));
    await pumpEventQueue();
    await controller.cancel().timeout(const Duration(seconds: 2));

    expect(container.read(singleApplyControllerProvider).running, isFalse);
    expect(processor.cancelled, 'job');
  });
}
