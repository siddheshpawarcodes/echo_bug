import 'package:echobug/core/di/repository_providers.dart';
import 'package:echobug/core/di/usecase_providers.dart';
import 'package:echobug/core/result/result.dart';
import 'package:echobug/core/theme/app_theme.dart';
import 'package:echobug/domain/entities/audio_file_ref.dart';
import 'package:echobug/domain/entities/background_profile.dart';
import 'package:echobug/domain/usecases/generate_preview_usecase.dart';
import 'package:echobug/presentation/features/record/record_controller.dart';
import 'package:echobug/presentation/features/record/record_screen.dart';
import 'package:echobug/presentation/features/record/record_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _take = AudioFileRef(path: '/take.m4a', name: 'take.m4a', ext: 'm4a');

final _backdrop = BackgroundProfile(
    id: 'a', name: 'A', createdDate: DateTime(2026), modifiedDate: DateTime(2026));

/// Counts the call that deletes the take instead of touching the disk.
class _Record extends RecordController {
  _Record(this.initial);
  final RecordState initial;
  int deletions = 0;

  @override
  RecordState build() => initial;

  @override
  Future<void> reRecord() async => deletions++;
}

class _Preview extends Fake implements GeneratePreviewUseCase {
  @override
  Future<Result<String>> call(AudioFileRef source, BackgroundProfile profile) async =>
      const Result.ok('/preview.m4a');
}

void main() {
  test('retrying renders the preview from the same take', () async {
    final container = ProviderContainer(overrides: [
      profilesProvider.overrideWith((ref) => Stream.value([_backdrop])),
      generatePreviewUseCaseProvider.overrideWithValue(_Preview()),
      recordControllerProvider.overrideWith(() => _Record(const RecordState(
          phase: RecordPhase.error, profileId: 'a', recordedFile: _take))),
    ]);
    addTearDown(container.dispose);
    container.listen(profilesProvider, (_, _) {});

    await container.read(recordControllerProvider.notifier).retryPreview();

    final state = container.read(recordControllerProvider);
    expect(state.phase, RecordPhase.ready);
    expect(state.recordedFile, _take);
    expect(state.previewPath, '/preview.m4a');
  });

  Future<_Record> show(WidgetTester tester, RecordPhase phase) async {
    final record = _Record(RecordState(phase: phase, profileId: 'a', recordedFile: _take));
    await tester.pumpWidget(ProviderScope(
      overrides: [
        profilesProvider.overrideWith((ref) => Stream.value([_backdrop])),
        recordControllerProvider.overrideWith(() => record),
      ],
      child: MaterialApp(theme: AppTheme.light, home: const RecordScreen()),
    ));
    await tester.pump();
    return record;
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.tap(find.text(label));
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('"Try again" after a failed preview keeps the take', (tester) async {
    final record = await show(tester, RecordPhase.error);
    await tap(tester, 'Try again');
    expect(record.deletions, 0);
  });

  for (final (phase, button) in [(RecordPhase.ready, 'Re-record'), (RecordPhase.error, 'Discard')]) {
    testWidgets('"$button" asks before deleting the take', (tester) async {
      final record = await show(tester, phase);
      await tap(tester, button);
      await tap(tester, 'Keep');
      expect(record.deletions, 0);

      await tap(tester, button);
      await tap(tester, 'Delete');
      expect(record.deletions, 1);
    });
  }
}
