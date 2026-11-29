import 'dart:io';
import 'dart:typed_data';

import 'package:hive/hive.dart';

import 'package:weebdesk_app/core/storage/hive_boxes.dart';
import 'package:weebdesk_app/core/storage/models/streak_model.dart';

late Directory _dir;

/// Opens the app's Hive boxes in memory. Avoids the path_provider channel
/// that `Hive.initFlutter()` needs, and file I/O that never completes inside
/// `testWidgets`' fake async zone.
Future<void> initTestHive() async {
  _dir = await Directory.systemTemp.createTemp('anirank_test_');
  Hive.init(_dir.path);
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(StreakModelAdapter());
  }
  await Hive.openBox<String>(HiveBoxes.identity, bytes: Uint8List(0));
  await Hive.openBox<StreakModel>(HiveBoxes.streak, bytes: Uint8List(0));
  await Hive.openBox<String>(HiveBoxes.arcadeState, bytes: Uint8List(0));
}

Future<void> tearDownTestHive() async {
  await Hive.close();
  await _dir.delete(recursive: true);
}
