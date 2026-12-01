import 'dart:math';

import '../domain/auction_models.dart';
import 'auction_bot_roster.dart';

/// Local mirror of the server's `AuctionMatchService` rules for a bot match.
/// You are always p1.
class AuctionBotEngine {
  AuctionBotEngine({required this.playerName, Random? random})
    : _random = random ?? Random() {
    _lots = ([...kBotRoster]..shuffle(_random)).sublist(0, kAuctionLotCount);
    _endsAt = _deadline();
  }

  static const String botName = 'Rival Bot';

  final String playerName;
  final Random _random;

  late final List<BotLot> _lots;
  final Map<AuctionSide, int> _budgets = {
    AuctionSide.p1: kAuctionBudget,
    AuctionSide.p2: kAuctionBudget,
  };
  final Map<AuctionSide, List<AuctionPick>> _squads = {
    AuctionSide.p1: [],
    AuctionSide.p2: [],
  };
  final List<ResolvedLot> _resolved = [];
  int _index = 0;
  bool _done = false;
  late DateTime _endsAt;

  /// The bot's sealed bid on the last resolved lot, for the reveal.
  int lastBotBid = 0;

  AuctionRoom get room => AuctionRoom(
    code: 'BOT',
    status: _done ? AuctionStatus.battle : AuctionStatus.bidding,
    you: AuctionSide.p1,
    isBotMatch: true,
    p1: _player(AuctionSide.p1, playerName),
    p2: _player(AuctionSide.p2, botName),
    currentLot: _done
        ? null
        : AuctionLot(index: _index, clue: _lots[_index].clue, endsAt: _endsAt),
    resolvedLots: List.unmodifiable(_resolved),
  );

  /// Resolves the active lot if its timer has run out.
  AuctionRoom refresh() {
    if (!_done && !DateTime.now().isBefore(_endsAt)) _resolve(0);
    return room;
  }

  AuctionRoom bid(int amount) {
    if (!_done) _resolve(amount.clamp(0, _budgets[AuctionSide.p1]!));
    return room;
  }

  AuctionPlayer _player(AuctionSide side, String name) => AuctionPlayer(
    name: name,
    budget: _budgets[side]!,
    squad: List.unmodifiable(_squads[side]!),
  );

  DateTime _deadline() =>
      DateTime.now().add(const Duration(seconds: kAuctionLotSeconds));

  bool _full(AuctionSide side) => _squads[side]!.length >= kAuctionSquadSize;

  void _resolve(int yourBid) {
    final botBid = lastBotBid = _botBid();
    final winner = yourBid > botBid
        ? AuctionSide.p1
        : botBid > yourBid
        ? AuctionSide.p2
        : _tieBreak();
    _award(winner, winner == AuctionSide.p1 ? yourBid : botBid);
    _advance();
  }

  /// Once a squad is full, the opponent takes the remaining lots for free.
  void _advance() {
    while (true) {
      final p1Full = _full(AuctionSide.p1);
      final p2Full = _full(AuctionSide.p2);
      if ((p1Full && p2Full) || _index + 1 >= _lots.length) {
        _done = true;
        return;
      }
      _index++;
      if (!p1Full && !p2Full) {
        _endsAt = _deadline();
        return;
      }
      _award(p1Full ? AuctionSide.p2 : AuctionSide.p1, 0);
    }
  }

  void _award(AuctionSide side, int paid) {
    _squads[side]!.add(
      AuctionPick(character: _lots[_index].character, paid: paid),
    );
    _budgets[side] = _budgets[side]! - paid;
    _resolved.add(ResolvedLot(index: _index, winner: side, paid: paid));
  }

  AuctionSide _tieBreak() {
    final p1 = _squads[AuctionSide.p1]!.length;
    final p2 = _squads[AuctionSide.p2]!.length;
    if (p1 != p2) return p1 < p2 ? AuctionSide.p1 : AuctionSide.p2;
    return _random.nextBool() ? AuctionSide.p1 : AuctionSide.p2;
  }

  /// Fair share per open slot, scaled by power; at least the fair share when
  /// every remaining lot is needed.
  int _botBid() {
    final budget = _budgets[AuctionSide.p2]!;
    final slotsLeft = kAuctionSquadSize - _squads[AuctionSide.p2]!.length;
    if (slotsLeft <= 0 || budget <= 0) return 0;

    final fairShare = budget / slotsLeft;
    var bid = (fairShare * _lots[_index].character.powerLevel / 70).round();
    if (_lots.length - _index <= slotsLeft) bid = max(bid, fairShare.floor());
    return bid.clamp(0, budget);
  }
}
