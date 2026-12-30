import 'dart:io';

import 'package:path/path.dart' as p;

import 'logging/app_logger.dart';

/// Set once by Bootstrap; both stay null in unit tests that don't need them.
String? appContainerRoot;
String? keptFilesDir;

final _iosContainer = RegExp(r'^.*/Containers/Data/Application/[^/]+');
final _purgeable = RegExp(r'/(cache|Caches|tmp)/');

/// Moves Hive's files for [boxes] from [from] to [to], never over an existing
/// database.
Future<void> moveDatabase(Directory from, Directory to, List<String> boxes) async {
  await to.create(recursive: true);
  for (final box in boxes) {
    for (final name in ['$box.hive', '$box.hivec']) {
      final old = File(p.join(from.path, name));
      final dest = p.join(to.path, name);
      if (await old.exists() && !await File(dest).exists()) await old.rename(dest);
    }
    final lock = File(p.join(from.path, '$box.lock'));
    if (await lock.exists()) await lock.delete();
  }
}

/// iOS moves the app's container on every update, so a saved absolute path is
/// re-rooted when read. Other paths pass through unchanged.
String? rebasePath(String? path) {
  final root = appContainerRoot;
  return root == null ? path : path?.replaceFirst(_iosContainer, root);
}

/// The system picker returns a cache copy the OS may delete at any time, so a
/// file that is saved by path is copied into app storage first.
// shortcut: replaced or deleted backdrops leave their copy behind until Reset;
// add reference-counted cleanup if storage use matters.
Future<String?> keepFile(String? path) async {
  final dir = keptFilesDir;
  if (path == null || dir == null || !_purgeable.hasMatch(path)) return path;
  try {
    if (!await File(path).exists()) return path;
    // A folder per copy keeps the original file name, which the UI shows.
    final dest = p.join(dir, '${DateTime.now().microsecondsSinceEpoch}', p.basename(path));
    await File(dest).parent.create(recursive: true);
    await File(path).copy(dest);
    return dest;
  } catch (e) {
    AppLogger.w('Could not keep a copy of $path', error: e);
    return path;
  }
}
