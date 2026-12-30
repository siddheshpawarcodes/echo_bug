import 'dart:io';

import 'package:echobug/core/app_paths.dart';
import 'package:echobug/data/mappers/history_mapper.dart';
import 'package:echobug/data/models/history_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() {
    appContainerRoot = null;
    keptFilesDir = null;
  });

  const old = '/var/mobile/Containers/Data/Application/OLD/Documents/EchoBug/a.wav';
  const now = '/var/mobile/Containers/Data/Application/NEW';

  test('a path saved before an app update points into the new container', () {
    appContainerRoot = now;
    final entry = HistoryModel(
      id: 'h', sourcePath: old, outputPath: old, date: DateTime(2026),
      profileName: 'x', processingMillis: 1, status: 0).toEntity();
    expect(entry.outputPath, '$now/Documents/EchoBug/a.wav');
    expect(entry.sourcePath, '$now/Documents/EchoBug/a.wav');
    expect(rebasePath('/storage/emulated/0/EchoBug/a.wav'), '/storage/emulated/0/EchoBug/a.wav');
  });

  test('the database moves out of Documents without overwriting one', () async {
    final tmp = await Directory.systemTemp.createTemp('echobug_db_');
    addTearDown(() => tmp.delete(recursive: true));
    final docs = await Directory('${tmp.path}/Documents').create();
    final support = await Directory('${tmp.path}/Support').create();
    File('${docs.path}/user.hive').writeAsStringSync('mine');
    File('${docs.path}/user.lock').writeAsStringSync('');
    File('${docs.path}/settings.hive').writeAsStringSync('stale');
    File('${support.path}/settings.hive').writeAsStringSync('current');
    File('${docs.path}/talk.wav').writeAsStringSync('audio');

    await moveDatabase(docs, support, ['user', 'settings']);

    expect(File('${support.path}/user.hive').readAsStringSync(), 'mine');
    expect(File('${docs.path}/user.hive').existsSync(), isFalse);
    expect(File('${docs.path}/user.lock').existsSync(), isFalse);
    expect(File('${support.path}/settings.hive').readAsStringSync(), 'current');
    expect(File('${docs.path}/talk.wav').existsSync(), isTrue);
  });

  test('a picked cache file survives the cache being emptied', () async {
    final tmp = await Directory.systemTemp.createTemp('echobug_paths_');
    addTearDown(() => tmp.delete(recursive: true));
    final picked = File('${tmp.path}/cache/music.mp3');
    await picked.create(recursive: true);
    await picked.writeAsString('music');
    keptFilesDir = '${tmp.path}/picked';

    final kept = (await keepFile(picked.path))!;
    await picked.delete();

    expect(kept, startsWith(keptFilesDir!));
    expect(kept, endsWith('/music.mp3'));
    expect(await File(kept).readAsString(), 'music');
    expect(await keepFile(kept), kept);
    expect(await keepFile(picked.path), picked.path);
  });
}
