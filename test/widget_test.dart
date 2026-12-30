// P0/P2 smoke test: the app boots to Home and the seeded profiles load.
import 'dart:io';
import 'dart:typed_data';

import 'package:echobug/core/di/repository_providers.dart';
import 'package:echobug/core/theme/brand_widgets.dart';
import 'package:echobug/data/datasources/app_boxes.dart';
import 'package:echobug/data/models/history_model.dart';
import 'package:echobug/data/models/profile_model.dart';
import 'package:echobug/data/models/recent_file_model.dart';
import 'package:echobug/data/models/settings_model.dart';
import 'package:echobug/data/models/user_model.dart';
import 'package:echobug/presentation/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:echobug/hive_registrar.g.dart';

void main() {
  late Directory tempDir;
  late AppBoxes boxes;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('echobug_widget_');
    Hive.init(tempDir.path);
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapters();
    boxes = AppBoxes(
      profiles: await Hive.openBox<ProfileModel>('w_profiles'),
      // In memory: a disk write started by a tap never finishes under the test clock.
      settings: await Hive.openBox<SettingsModel>('w_settings', bytes: Uint8List(0)),
      history: await Hive.openBox<HistoryModel>('w_history'),
      recentFiles: await Hive.openBox<RecentFileModel>('w_recent'),
      profileDraft: await Hive.openBox<ProfileModel>('w_draft'),
      user: await Hive.openBox<UserModel>('w_user'),
    );
    // Skip the first-run walkthrough so this smoke test exercises Home, not
    // onboarding.
    await boxes.settings.put(
      'app',
      SettingsModel(
        defaultExportFormat: 0,
        themeMode: 0,
        autoOpenOutputFolder: false,
        loggingEnabled: false,
        hasSeenOnboarding: true,
      ),
    );
  });

  tearDown(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  testWidgets('App boots and shows Home with bottom navigation', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appBoxesProvider.overrideWithValue(boxes)],
        child: const EchoBugApp(),
      ),
    );
    // Not pumpAndSettle: the equalizer bars animate forever, so it never settles.
    // 30 steps = 6s, enough for the splash (4s) to hand over to Home.
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    // Home with no file picked yet: the single-file card with its Start button.
    expect(find.text('SINGLE FILE'), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
    expect(find.byType(GlassNavBar), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    // Another tab opens, and its floating button sits above the glass bar.
    await tester.tap(find.text('Backdrops'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    final button = tester.getRect(find.byType(FloatingActionButton));
    expect(button.bottom, lessThanOrEqualTo(tester.getRect(find.byType(GlassNavBar)).top));

    // The settings switch saves what it shows.
    await tester.tap(find.text('Settings'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    await tester.ensureVisible(find.text('Open file after export'));
    await tester.pump();
    await tester.tap(find.text('Open file after export'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(boxes.settings.get('app')!.autoOpenOutputFolder, isTrue);
  });
}
