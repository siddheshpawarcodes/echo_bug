import 'dart:io';

import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../data/datasources/app_boxes.dart';
import '../../data/mappers/profile_mapper.dart';
import '../../data/mappers/user_mapper.dart';
import '../../data/models/history_model.dart';
import '../../data/models/profile_model.dart';
import '../../data/models/recent_file_model.dart';
import '../../data/models/settings_model.dart';
import '../../data/models/user_model.dart';
import '../../data/seed/default_profiles.dart';
import '../../hive_registrar.g.dart';
import '../app_paths.dart';
import '../constants/app_constants.dart';
import '../logging/app_logger.dart';

/// One-time application bootstrap run before `runApp` (SRS §16, P0/P1).
///
/// Initializes Hive CE, registers the generated adapters, opens the typed
/// boxes, and seeds the built-in profiles on first launch. Returns the opened
/// [AppBoxes] for injection into Riverpod.
class Bootstrap {
  Bootstrap._();

  static Future<AppBoxes> init() async {
    final docs = await getApplicationDocumentsDirectory();
    final support = await getApplicationSupportDirectory();
    if (Platform.isIOS) {
      await _openDocumentsToFiles(docs, support);
      Hive.init(support.path);
    } else {
      await Hive.initFlutter();
    }
    Hive.registerAdapters();

    final boxes = AppBoxes(
      profiles: await Hive.openBox<ProfileModel>(AppConstants.profilesBox),
      settings: await Hive.openBox<SettingsModel>(AppConstants.settingsBox),
      history: await Hive.openBox<HistoryModel>(AppConstants.historyBox),
      recentFiles:
          await Hive.openBox<RecentFileModel>(AppConstants.recentFilesBox),
      profileDraft: await Hive.openBox<ProfileModel>(AppConstants.profileDraftBox),
      user: await Hive.openBox<UserModel>(AppConstants.userBox),
    );

    appContainerRoot = p.dirname(docs.path);
    keptFilesDir = p.join(support.path, 'picked');

    await _seedDefaultProfiles(boxes);
    await _keepSavedFiles(boxes);

    AppLogger.i('Bootstrap complete: Hive ready, ${boxes.profiles.length} profiles.');
    return boxes;
  }

  /// iOS shows Documents in the Files app (Info.plist), so exports belong
  /// there and the database does not.
  static Future<void> _openDocumentsToFiles(Directory docs, Directory support) async {
    await moveDatabase(docs, support, [
      AppConstants.profilesBox,
      AppConstants.settingsBox,
      AppConstants.historyBox,
      AppConstants.recentFilesBox,
      AppConstants.profileDraftBox,
      AppConstants.userBox,
    ]);
    // Earlier dataset output was left where the user couldn't reach it.
    final hidden = Directory(p.join(support.path, 'dataset_staging'));
    final visible = p.join(docs.path, AppConstants.iosDatasetFolder);
    if (await hidden.exists() && !await Directory(visible).exists()) await hidden.rename(visible);
  }

  /// Moves files that were saved while still in the picker's cache.
  static Future<void> _keepSavedFiles(AppBoxes boxes) async {
    for (final box in [boxes.profiles, boxes.profileDraft]) {
      for (final key in box.keys.toList()) {
        final saved = box.get(key)!.toEntity();
        final kept = saved.copyWith(
          musicFilePath: await keepFile(saved.musicFilePath),
          calibrationVoiceSamplePath: await keepFile(saved.calibrationVoiceSamplePath),
          coverImagePath: await keepFile(saved.coverImagePath),
        );
        if (kept != saved) await box.put(key, kept.toModel());
      }
    }
    for (final key in boxes.user.keys.toList()) {
      final saved = boxes.user.get(key)!.toEntity();
      final kept = saved.copyWith(photoPath: await keepFile(saved.photoPath));
      if (kept != saved) await boxes.user.put(key, kept.toModel());
    }
  }

  /// Seeds the six built-in profiles only when the profiles box is empty.
  static Future<void> _seedDefaultProfiles(AppBoxes boxes) async {
    if (boxes.profiles.isNotEmpty) return;
    final now = DateTime.now();
    for (final profile in defaultProfiles(now)) {
      await boxes.profiles.put(profile.id, profile.toModel());
    }
    AppLogger.i('Seeded ${boxes.profiles.length} default profiles.');
  }
}
