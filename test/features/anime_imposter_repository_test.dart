import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/features/anime_imposter/data/imposter_repository.dart';
import 'package:weebdesk_app/features/anime_imposter/domain/imposter_models.dart';

import '../test_utils/fake_api.dart';
import '../test_utils/hive_test_setup.dart';

void main() {
  setUp(initTestHive);
  tearDown(tearDownTestHive);

  /// The fake answers 404; only the request that went out matters here.
  Future<FakeApi> send(
    Future<Object?> Function(ImposterRepository repo) call,
  ) async {
    final api = FakeApi();
    final container = ProviderContainer(overrides: api.overrides);
    addTearDown(container.dispose);
    await expectLater(
      call(container.read(imposterRepositoryProvider)),
      throwsA(anything),
    );
    return api;
  }

  test('create sends the trimmed nickname as player_name', () async {
    final api = await send(
      (r) => r.create(nickname: '  Rin  ', clueRounds: 2, hint: true),
    );
    expect(api.requests.single.data, {
      'player_name': 'Rin',
      'clue_cycles': 2,
      'imposter_hint_enabled': true,
    });
  });

  test('join posts to the room with player_name', () async {
    final api = await send((r) => r.join(code: 'ABC123', nickname: ' Rin '));
    expect(api.calls.single, 'POST /api/v1/arcade/imposter/rooms/ABC123/join');
    expect(api.requests.single.data, {'player_name': 'Rin'});
  });

  test('vote names the player by room id', () async {
    final api = await send((r) => r.vote('ABC123', 2));
    expect(api.calls.single, 'POST /api/v1/arcade/imposter/rooms/ABC123/vote');
    expect(api.requests.single.data, {'target_id': 2});
  });

  test('a finished room parses the shape the API sends', () {
    final room = ImposterRoom.fromJson({
      'code': 'ABC123',
      'status': 'result',
      'host_id': 1,
      'me_id': 2,
      'clue_rounds': 1,
      'imposter_hint': true,
      'round': 1,
      'turn_player_id': null,
      'players': [
        {'id': 1, 'name': 'Rin', 'has_voted': true},
        {'id': 2, 'name': 'Sora', 'has_voted': true},
      ],
      'clues': [
        {'player_id': 3, 'cycle': 1, 'word': 'straw', 'player_name': 'Mio'},
      ],
      'me': {
        'role': 'crew',
        'character': {'name': 'Luffy'},
      },
      'result': {
        'imposter_id': 3,
        'imposter_name': 'Mio',
        'winner': 'crew',
        'character': {'name': 'Luffy'},
        'votes': {'3': 2},
      },
    });
    expect(room.phase, ImposterPhase.result);
    expect(room.isHost, isFalse);
    expect(room.iWon, isTrue);
    expect(room.result!.tally, {3: 2});
    // The imposter left, so the name comes from the result itself.
    expect(room.result!.imposterName, 'Mio');
    expect(room.clues.single.playerName, 'Mio');
  });
}
