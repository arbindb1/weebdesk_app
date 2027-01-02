import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'package:weebdesk_app/core/storage/hive_boxes.dart';
import 'package:weebdesk_app/features/progression/application/progression_controller.dart';

import '../../test_utils/fake_api.dart';
import '../../test_utils/hive_test_setup.dart';

void main() {
  setUp(initTestHive);
  tearDown(tearDownTestHive);

  test('a locked finish is never sent or stored', () async {
    await Hive.box<String>(
      HiveBoxes.identity,
    ).put('progression_cache', '{"level":1,"xp":0}');
    final api = FakeApi();
    final container = ProviderContainer(overrides: api.overrides);
    addTearDown(container.dispose);
    final controller = container.read(progressionControllerProvider.notifier);

    final error = await controller.equipLicenseTier('C-Rank', minLevel: 10);

    expect(error, 'Unlocks at Lv. 10');
    expect(api.calls.any((c) => c.contains('license-tier')), isFalse);
    expect(container.read(progressionControllerProvider).licenseTier, isNull);
  });
}
