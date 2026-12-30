import 'package:flutter/material.dart' show ThemeMode;

import '../../core/app_paths.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/enums.dart';
import '../models/settings_model.dart';
import 'enum_mapper.dart';

/// Maps [SettingsModel] (Hive) ⇄ [AppSettings] (domain).
extension SettingsModelMapper on SettingsModel {
  AppSettings toEntity() => AppSettings(
        defaultExportFolder: rebasePath(defaultExportFolder),
        defaultExportFormat: ExportFormat.values.fromIndex(defaultExportFormat),
        themeMode: ThemeMode.values.fromIndex(themeMode, fallback: ThemeMode.dark),
        autoOpenOutputFolder: autoOpenOutputFolder,
        loggingEnabled: loggingEnabled,
        hasSeenOnboarding: hasSeenOnboarding,
      );
}

extension AppSettingsMapper on AppSettings {
  SettingsModel toModel() => SettingsModel(
        defaultExportFolder: defaultExportFolder,
        defaultExportFormat: defaultExportFormat.index,
        themeMode: themeMode.index,
        autoOpenOutputFolder: autoOpenOutputFolder,
        loggingEnabled: loggingEnabled,
        hasSeenOnboarding: hasSeenOnboarding,
      );
}
