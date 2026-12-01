import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/kbc_repository.dart';
import '../domain/kbc_trio.dart';

enum KbcStatsSource { counting, live, lastKnown, sample, unavailable }

class KbcRound {
  const KbcRound({
    required this.trio,
    this.picks = const {},
    this.stats,
    this.source = KbcStatsSource.counting,
  });

  final KbcTrio trio;

  /// Role to character id.
  final Map<KbcRole, String> picks;
  final Map<String, RoleSplit>? stats;

  /// Meaningful only once [isRevealed].
  final KbcStatsSource source;

  bool get isRevealed => picks.length == KbcRole.values.length;

  KbcRole? roleOf(String characterId) {
    for (final MapEntry(:key, :value) in picks.entries) {
      if (value == characterId) return key;
    }
    return null;
  }
}

class KbcController extends AutoDisposeAsyncNotifier<KbcRound> {
  int _mockIndex = 0;
  bool _disposed = false;

  @override
  Future<KbcRound> build() {
    _disposed = false;
    ref.onDispose(() => _disposed = true);
    return _load();
  }

  Future<KbcRound> _load({String? after}) async {
    final trio = await ref
        .read(kbcRepositoryProvider)
        .fetchTrio(after: after, mockIndex: _mockIndex);
    return KbcRound(trio: trio);
  }

  /// Assigns [role], moving the character off any other role. Tapping the
  /// current role again clears it. The third pick locks the round.
  Future<void> pick(String characterId, KbcRole role) async {
    final round = state.valueOrNull;
    if (state.isLoading || round == null || round.isRevealed) return;

    final holder = round.picks[role];
    if (holder != null && holder != characterId) return;

    final picks = Map.of(round.picks)
      ..removeWhere((_, id) => id == characterId);
    if (holder != characterId) picks[role] = characterId;

    final trio = round.trio;
    final next = KbcRound(
      trio: trio,
      picks: picks,
      stats: trio.stats,
      source: trio.isSample ? KbcStatsSource.sample : KbcStatsSource.counting,
    );
    state = AsyncData(next);
    if (!next.isRevealed || trio.isSample) return;

    final live = await ref.read(kbcRepositoryProvider).vote(trio, picks);
    // The player may have left or moved on while the vote was in flight.
    if (_disposed || !identical(state.valueOrNull, next)) return;

    state = AsyncData(
      KbcRound(
        trio: trio,
        picks: picks,
        stats: live ?? trio.stats,
        source: live != null
            ? KbcStatsSource.live
            : trio.stats != null
            ? KbcStatsSource.lastKnown
            : KbcStatsSource.unavailable,
      ),
    );
  }

  Future<void> nextTrio() async {
    final round = state.valueOrNull;
    if (state.isLoading || round == null) return;
    _mockIndex++;
    state = const AsyncLoading();
    final next = await _load(after: round.trio.id);
    if (!_disposed) state = AsyncData(next);
  }
}

final kbcControllerProvider =
    AsyncNotifierProvider.autoDispose<KbcController, KbcRound>(
      KbcController.new,
    );
