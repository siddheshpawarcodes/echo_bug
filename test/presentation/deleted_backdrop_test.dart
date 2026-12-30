import 'dart:async';

import 'package:echobug/core/di/auth_providers.dart';
import 'package:echobug/core/di/repository_providers.dart';
import 'package:echobug/core/theme/app_theme.dart';
import 'package:echobug/domain/entities/audio_file_ref.dart';
import 'package:echobug/domain/entities/background_profile.dart';
import 'package:echobug/presentation/features/batch/batch_controller.dart';
import 'package:echobug/presentation/features/batch/batch_screen.dart';
import 'package:echobug/presentation/features/batch/batch_state.dart';
import 'package:echobug/presentation/features/home/home_controller.dart';
import 'package:echobug/presentation/features/home/home_screen.dart';
import 'package:echobug/presentation/features/record/record_controller.dart';
import 'package:echobug/presentation/features/record/record_screen.dart';
import 'package:echobug/presentation/features/record/record_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _file = AudioFileRef(path: '/v.wav', name: 'v.wav', ext: 'wav');

BackgroundProfile _profile(String id) => BackgroundProfile(
    id: id, name: 'Backdrop $id', createdDate: DateTime(2026), modifiedDate: DateTime(2026));

class _Home extends HomeController {
  @override
  HomeState build() => const HomeState(file: _file, profileId: 'a');
}

class _Batch extends BatchController {
  @override
  BatchState build() => const BatchState(files: [_file], profileId: 'a');
}

class _Record extends RecordController {
  _Record(this.initial);
  final RecordState initial;

  @override
  RecordState build() => initial;
}

void main() {
  /// Shows [screen] with backdrop "a" selected, then deletes "a".
  Future<void> deleteSelected(WidgetTester tester, Widget screen, [RecordState? record]) async {
    final profiles = StreamController<List<BackgroundProfile>>();
    addTearDown(profiles.close);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        profilesProvider.overrideWith((ref) => profiles.stream),
        historyProvider.overrideWith((ref) => const Stream.empty()),
        currentUserProvider.overrideWith((ref) => const Stream.empty()),
        settingsStreamProvider.overrideWith((ref) => const Stream.empty()),
        homeControllerProvider.overrideWith(_Home.new),
        batchControllerProvider.overrideWith(_Batch.new),
        if (record != null) recordControllerProvider.overrideWith(() => _Record(record)),
      ],
      child: MaterialApp(theme: AppTheme.light, home: screen),
    ));
    profiles.add([_profile('a'), _profile('b')]);
    await tester.pump();
    await tester.pump();
    profiles.add([_profile('b')]);
    await tester.pump();
    await tester.pump();
    expect(tester.takeException(), isNull);
  }

  bool enabled(WidgetTester tester, String label) => tester
      .widget<ButtonStyleButton>(
          find.ancestor(of: find.text(label), matching: find.bySubtype<ButtonStyleButton>()))
      .enabled;

  testWidgets('Home clears a deleted backdrop', (tester) async {
    await deleteSelected(tester, const HomeScreen());
    expect(enabled(tester, 'Apply & Export'), isFalse);
    expect(enabled(tester, 'Preview'), isFalse);
  });

  testWidgets('Batch clears a deleted backdrop', (tester) async {
    await deleteSelected(tester, const BatchScreen());
    expect(enabled(tester, 'Apply to 1 file'), isFalse);
  });

  testWidgets('Record lets a finished take move to another backdrop', (tester) async {
    await deleteSelected(tester, const RecordScreen(),
        const RecordState(phase: RecordPhase.ready, profileId: 'a', recordedFile: _file));
    expect(enabled(tester, 'Use this'), isFalse);
    final dropdown = tester.widget<DropdownButton<String>>(find.byType(DropdownButton<String>));
    expect(dropdown.onChanged, isNotNull);
  });
}
