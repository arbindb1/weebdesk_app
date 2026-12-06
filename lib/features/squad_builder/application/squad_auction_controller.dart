import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_error.dart';
import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../../core/storage/arcade_state/arcade_state_repository.dart';
import '../../arcade/domain/arcade_mode.dart';
import '../data/auction_bot_engine.dart';
import '../data/auction_repository.dart';
import '../domain/auction_models.dart';

@immutable
class SquadAuctionState {
  const SquadAuctionState({
    this.room,
    this.reveal,
    this.bid = 0,
    this.lockedBid,
    this.secondsLeft = kAuctionLotSeconds,
    this.busy = false,
    this.offline = false,
    this.error,
  });

  /// Null while in the lobby with no room.
  final AuctionRoom? room;

  /// Set while the reveal overlay is up.
  final LotReveal? reveal;

  /// The amount on the stepper, not yet locked.
  final int bid;

  /// The amount locked in for the current lot.
  final int? lockedBid;
  final int secondsLeft;
  final bool busy;

  /// Playing the local bot.
  final bool offline;
  final String? error;

  bool get locked => lockedBid != null || (room?.me.hasBid ?? false);

  /// Drafting is over and the last reveal has been shown.
  bool get readyForBattle => (room?.draftDone ?? false) && reveal == null;

  SquadAuctionState copyWith({
    AuctionRoom? room,
    LotReveal? Function()? reveal,
    int? bid,
    int? Function()? lockedBid,
    int? secondsLeft,
    bool? busy,
    String? Function()? error,
  }) => SquadAuctionState(
    room: room ?? this.room,
    reveal: reveal == null ? this.reveal : reveal(),
    bid: bid ?? this.bid,
    lockedBid: lockedBid == null ? this.lockedBid : lockedBid(),
    secondsLeft: secondsLeft ?? this.secondsLeft,
    busy: busy ?? this.busy,
    offline: offline,
    error: error == null ? this.error : error(),
  );
}

class SquadAuctionController extends AutoDisposeNotifier<SquadAuctionState> {
  static const Duration pollInterval = Duration(milliseconds: 1500);
  static const Duration revealDuration = Duration(milliseconds: 1600);

  /// How long "Play vs Rival Bot" waits for the API before going offline.
  static const Duration botFallbackAfter = Duration(seconds: 3);

  Timer? _poll;
  Timer? _countdown;
  Timer? _reveal;
  AuctionBotEngine? _bot;
  bool _polling = false;

  /// Bumped on leave/dispose so late responses are dropped.
  int _session = 0;

  @override
  SquadAuctionState build() {
    ref.onDispose(_stop);
    return const SquadAuctionState();
  }

  AuctionRepository get _repo => ref.read(auctionRepositoryProvider);

  Future<void> createRoom(String name) => _enter(() => _repo.create(name));

  Future<void> joinRoom(String code, String name) =>
      _enter(() => _repo.join(code.trim().toUpperCase(), name));

  /// Uses the server bot, or the local one when the API is unreachable.
  Future<void> playBot(String name) => _enter(
    () => _repo.create(name, vsBot: true).timeout(botFallbackAfter),
    fallback: () => _bot = AuctionBotEngine(playerName: name),
  );

  Future<void> _enter(
    Future<AuctionRoom> Function() request, {
    AuctionBotEngine Function()? fallback,
  }) async {
    if (state.busy) return;
    final session = _session;
    state = const SquadAuctionState(busy: true);

    AuctionRoom room;
    try {
      room = await request();
      if (session != _session) return;
    } catch (e) {
      if (session != _session) return;
      if (fallback == null) {
        state = SquadAuctionState(error: _message(e));
        return;
      }
      debugPrint('Squad auction: playing the offline bot ($e)');
      room = fallback().room;
    }

    state = SquadAuctionState(
      room: room,
      offline: _bot != null,
      secondsLeft: _secondsLeft(room),
    );
    // Never stack timers from an earlier match (e.g. a quick rematch).
    _stopMatchTimers();
    _reveal?.cancel();
    _polling = false;
    _poll = Timer.periodic(pollInterval, (_) => _refresh());
    _countdown = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void setBid(int amount) {
    final room = state.room;
    if (room == null || state.locked) return;
    state = state.copyWith(bid: amount.clamp(0, room.me.budget));
  }

  Future<void> lockBid() async {
    final room = state.room;
    final lot = room?.currentLot;
    if (room == null || lot == null) return;
    if (state.busy || state.locked || state.reveal != null) return;

    final amount = state.bid.clamp(0, room.me.budget);
    state = state.copyWith(lockedBid: () => amount, error: () => null);
    // Half the remaining budget or more counts as going big (ALL IN included).
    if (amount > 0 && amount * 2 >= room.me.budget) {
      unawaited(ref.read(arcadeStateRepositoryProvider).incrementAllIn());
    }

    final bot = _bot;
    if (bot != null) {
      _apply(bot.bid(amount));
      return;
    }

    final session = _session;
    state = state.copyWith(busy: true);
    try {
      final next = await _repo.bid(room.code, amount);
      if (session != _session) return;
      state = state.copyWith(busy: false);
      _apply(next);
    } catch (e) {
      if (session != _session) return;
      // Unlock only if this lot is still the one on the block.
      final same = state.room?.currentLot?.index == lot.index;
      state = state.copyWith(
        busy: false,
        lockedBid: same ? () => null : null,
        error: () => _message(e),
      );
    }
  }

  /// Back to the lobby.
  void leave() {
    _stop();
    state = const SquadAuctionState();
  }

  Future<void> _refresh() async {
    final room = state.room;
    if (room == null || _polling || room.draftDone) return;

    final bot = _bot;
    if (bot != null) {
      _apply(bot.refresh());
      return;
    }

    final session = _session;
    _polling = true;
    try {
      final next = await _repo.fetch(room.code);
      if (session == _session) _apply(next);
    } catch (e) {
      if (session == _session) {
        state = state.copyWith(error: () => _message(e));
      }
    } finally {
      if (session == _session) _polling = false;
    }
  }

  void _apply(AuctionRoom next) {
    final current = state.room;
    if (current == null) return;
    // A poll sent before a bid can land after it; drop stale views.
    if (next.resolvedLots.length < current.resolvedLots.length) return;

    final newLot = next.resolvedLots.length > current.resolvedLots.length;
    // A bid already on the next lot means none was sent for the resolved one.
    final carried = next.currentLot?.yourBid;
    final reveal = newLot
        ? revealBetween(
            current,
            next,
            myBid: carried == null ? state.lockedBid ?? 0 : 0,
            rivalBid: _bot?.lastBotBid,
          )
        : null;

    state = state.copyWith(
      room: next,
      reveal: reveal == null ? null : () => reveal,
      bid: newLot ? 0 : state.bid.clamp(0, next.me.budget),
      lockedBid: newLot ? () => carried : () => state.lockedBid ?? carried,
      secondsLeft: _secondsLeft(next),
      error: () => null,
    );

    if (reveal != null) {
      _reveal?.cancel();
      _reveal = Timer(revealDuration, () {
        state = state.copyWith(
          reveal: () => null,
          secondsLeft: _secondsLeft(state.room!),
        );
      });
    }
    if (next.draftDone) {
      _stopMatchTimers();
      // Passport stamp once per match: only the first draft-done view lands.
      if (!current.draftDone) {
        unawaited(
          ref
              .read(arcadeStateControllerProvider.notifier)
              .recordBonusRun(ArcadeMode.squadBuilder.name),
        );
      }
    }
  }

  void _tick() {
    final room = state.room;
    if (room == null) return;
    final left = _secondsLeft(room);
    if (left != state.secondsLeft) state = state.copyWith(secondsLeft: left);
  }

  int _secondsLeft(AuctionRoom room) {
    final endsAt = room.currentLot?.endsAt;
    if (endsAt == null) return kAuctionLotSeconds;
    final ms = endsAt.difference(DateTime.now()).inMilliseconds;
    return (ms / 1000).ceil().clamp(0, kAuctionLotSeconds);
  }

  String _message(Object error) {
    final status = error is DioException ? error.response?.statusCode : null;
    return switch (status) {
      404 => 'No room with that code.',
      409 => 'That room is not open for this.',
      503 => 'The auction is not set up on the server.',
      _ => apiErrorMessage(error),
    };
  }

  void _stopMatchTimers() {
    _poll?.cancel();
    _countdown?.cancel();
  }

  void _stop() {
    _session++;
    _stopMatchTimers();
    _reveal?.cancel();
    _bot = null;
    _polling = false;
  }
}

final squadAuctionProvider =
    NotifierProvider.autoDispose<SquadAuctionController, SquadAuctionState>(
      SquadAuctionController.new,
    );
