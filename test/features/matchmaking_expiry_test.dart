import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/features/multiplayer/application/matchmaking_controller.dart';
import 'package:weebdesk_app/features/multiplayer/data/multiplayer_repository.dart';
import 'package:weebdesk_app/features/multiplayer/domain/multiplayer_models.dart';

import '../test_utils/fake_api.dart';
import '../test_utils/hive_test_setup.dart';

class _Repo extends Fake implements MultiplayerRepository {
  @override
  Future<MatchmakingTicket> joinQueue({required String gameType}) async =>
      MatchmakingTicket.fromJson({'status': 'searching'});

  @override
  Future<MatchmakingTicket> getQueueStatus() async =>
      MatchmakingTicket.fromJson({'status': 'expired'});

  @override
  Future<void> leaveQueue() async {}
}

void main() {
  setUp(initTestHive);
  tearDown(tearDownTestHive);

  testWidgets('an expired search ends instead of spinning forever', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        ...FakeApi().overrides,
        multiplayerRepositoryProvider.overrideWithValue(_Repo()),
      ],
    );
    final sub = container.listen(matchmakingControllerProvider, (_, _) {});
    final controller = container.read(matchmakingControllerProvider.notifier);

    await controller.start(gameType: 'poster_snipe_1v1');
    expect(sub.read().phase, MatchmakingPhase.searching);
    await tester.pump(const Duration(seconds: 5));
    expect(sub.read().phase, MatchmakingPhase.empty);

    await controller.start(gameType: 'poster_snipe_1v1');
    expect(sub.read().phase, MatchmakingPhase.searching);
    await controller.cancel();
    container.dispose();
  });
}
