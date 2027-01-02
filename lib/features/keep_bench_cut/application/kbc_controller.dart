import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../../core/storage/arcade_state/arcade_state_repository.dart';
import '../../arcade/domain/arcade_mode.dart';
import '../../progression/application/progression_controller.dart';
import '../data/kbc_repository.dart';
import '../domain/kbc_trio.dart';
import '../domain/kbc_verdict.dart';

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

  /// The role the next tap assigns. Null once only the automatic Cut is left.
  KbcRole? get nextRole {
    if (!picks.containsKey(KbcRole.keep)) return KbcRole.keep;
    if (!picks.containsKey(KbcRole.bench)) return KbcRole.bench;
    return null;
  }

  KbcVerdict? get verdict => isRevealed ? KbcVerdict.judge(picks, stats) : null;

  KbcRole? roleOf(String characterId) {
    for (final MapEntry(:key, :value) in picks.entries) {
      if (value == characterId) return key;
    }
    return null;
  }
}

class KbcController extends AutoDisposeAsyncNotifier<KbcRound> {
  /// Beat between the Bench pick and the automatic Cut, leaving time to undo.
  static const Duration cutDelay = Duration(milliseconds: 220);

  int _mockIndex = 0;
  bool _disposed = false;
  Timer? _cutTimer;

  @override
  Future<KbcRound> build() {
    _disposed = false;
    ref.onDispose(() {
      _disposed = true;
      _cutTimer?.cancel();
    });
    return _load();
  }

  Future<KbcRound> _load({String? after}) async {
    final trio = await ref
        .read(kbcRepositoryProvider)
        .fetchTrio(after: after, mockIndex: _mockIndex);
    return KbcRound(trio: trio);
  }

  /// A locked character is released; any other takes the next open role. The
  /// Bench pick schedules the Cut for whoever is left.
  void tap(String characterId) {
    final round = state.valueOrNull;
    if (state.isLoading || round == null || round.isRevealed) return;

    final picks = Map.of(round.picks);
    final held = round.roleOf(characterId);
    if (held != null) {
      picks.remove(held);
    } else {
      final next = round.nextRole;
      if (next == null) return;
      picks[next] = characterId;
    }

    _cutTimer?.cancel();
    final updated = KbcRound(trio: round.trio, picks: picks);
    state = AsyncData(updated);
    if (updated.nextRole == null) _cutTimer = Timer(cutDelay, _cut);
  }

  Future<void> _cut() async {
    final round = state.valueOrNull;
    if (_disposed || round == null || round.isRevealed) return;

    final trio = round.trio;
    final last = trio.characters.firstWhere((c) => round.roleOf(c.id) == null);
    final picks = {...round.picks, KbcRole.cut: last.id};
    final next = KbcRound(
      trio: trio,
      picks: picks,
      stats: trio.stats,
      source: trio.isSample ? KbcStatsSource.sample : KbcStatsSource.counting,
    );
    state = AsyncData(next);
    _recordCompletion();
    _recordVerdict(next);
    if (trio.isSample) return;

    final live = await ref.read(kbcRepositoryProvider).vote(trio, picks);
    // The server counts a vote towards the daily streak.
    if (!_disposed && live != null) {
      unawaited(ref.read(progressionControllerProvider.notifier).refresh());
    }
    // The player may have left or moved on while the vote was in flight.
    if (_disposed || !identical(state.valueOrNull, next)) return;

    final settled = KbcRound(
      trio: trio,
      picks: picks,
      stats: live ?? trio.stats,
      source: live != null
          ? KbcStatsSource.live
          : trio.stats != null
          ? KbcStatsSource.lastKnown
          : KbcStatsSource.unavailable,
    );
    state = AsyncData(settled);
    _recordVerdict(settled);
  }

  bool _completionSaved = false;
  bool _verdictSaved = false;

  /// Passport stamp: once per trio, as soon as the Cut lands.
  void _recordCompletion() {
    if (_completionSaved) return;
    _completionSaved = true;
    unawaited(
      ref
          .read(arcadeStateControllerProvider.notifier)
          .recordBonusRun(ArcadeMode.keepBenchCut.name),
    );
  }

  /// Perk counter: once per trio, after the vote settles so pre-vote numbers
  /// never decide the verdict.
  void _recordVerdict(KbcRound round) {
    final verdict = round.verdict;
    if (_verdictSaved ||
        verdict == null ||
        round.source == KbcStatsSource.counting) {
      return;
    }
    _verdictSaved = true;
    final repo = ref.read(arcadeStateRepositoryProvider);
    switch (verdict) {
      case KbcVerdict.unhinged:
        unawaited(repo.incrementUnhinged());
      case KbcVerdict.based:
        unawaited(repo.incrementBased());
      case KbcVerdict.spicy:
        break;
    }
  }

  Future<void> nextTrio() async {
    final round = state.valueOrNull;
    if (state.isLoading || round == null) return;
    _cutTimer?.cancel();
    _completionSaved = false;
    _verdictSaved = false;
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
