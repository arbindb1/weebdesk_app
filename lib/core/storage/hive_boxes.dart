import 'package:hive_flutter/hive_flutter.dart';

import 'models/streak_model.dart';

abstract final class HiveBoxes {
  static const String identity = 'identity_box';

  /// Legacy pre-v1 streak box. Read once by the arcade state v1 migration.
  static const String streak = 'streak_box';
  static const String arcadeState = 'arcade_state_box';

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(StreakModelAdapter());
    await Future.wait([
      Hive.openBox<String>(identity),
      Hive.openBox<StreakModel>(streak),
      Hive.openBox<String>(arcadeState),
    ]);
  }
}
