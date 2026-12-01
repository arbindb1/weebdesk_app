import 'package:flutter/foundation.dart';

import '../../../core/network/json.dart';

const int kAuctionBudget = 100;
const int kAuctionSquadSize = 5;
const int kAuctionLotCount = 10;
const int kAuctionLotSeconds = 15;

enum AuctionSide {
  p1,
  p2;

  AuctionSide get other => this == p1 ? p2 : p1;

  static AuctionSide? parse(Object? value) =>
      values.where((s) => s.name == value).firstOrNull;
}

enum AuctionStatus { waiting, bidding, battle, finished }

@immutable
class AuctionCharacter {
  const AuctionCharacter({
    required this.id,
    required this.name,
    required this.powerLevel,
    this.imageUrl,
    this.stats = const {},
  });

  factory AuctionCharacter.fromJson(Json json) => AuctionCharacter(
    id: jsonInt(json['id']),
    name: json['name'] as String,
    imageUrl: json['image_url'] as String?,
    powerLevel: jsonInt(json['power_level']),
    stats: {
      for (final e in (json['stats'] as Map? ?? const {}).entries)
        '${e.key}': jsonInt(e.value),
    },
  );

  final int id;
  final String name;
  final String? imageUrl;
  final int powerLevel;

  /// attack, speed, iq, hax, durability.
  final Map<String, int> stats;

  AuctionCharacter withImage(String? url) => AuctionCharacter(
    id: id,
    name: name,
    powerLevel: powerLevel,
    imageUrl: url,
    stats: stats,
  );
}

@immutable
class AuctionPick {
  const AuctionPick({required this.character, required this.paid});

  final AuctionCharacter character;
  final int paid;
}

@immutable
class AuctionPlayer {
  const AuctionPlayer({
    this.name,
    this.budget = kAuctionBudget,
    this.hasBid = false,
    this.squad = const [],
  });

  factory AuctionPlayer.fromJson(Json json) => AuctionPlayer(
    name: json['name'] as String?,
    budget: jsonInt(json['budget']),
    hasBid: json['has_bid'] == true,
    squad: [
      for (final entry in (json['squad'] as List).cast<Json>())
        if (entry['character'] != null)
          AuctionPick(
            character: AuctionCharacter.fromJson(entry['character'] as Json),
            paid: jsonInt(entry['paid']),
          ),
    ],
  );

  final String? name;
  final int budget;
  final bool hasBid;
  final List<AuctionPick> squad;
}

/// The lot on the block. Only the clue is known until it resolves.
@immutable
class AuctionLot {
  const AuctionLot({
    required this.index,
    required this.clue,
    this.endsAt,
    this.yourBid,
  });

  factory AuctionLot.fromJson(Json json) => AuctionLot(
    index: jsonInt(json['index']),
    clue: json['vague_clue'] as String? ?? '???',
    endsAt: DateTime.tryParse('${json['lot_ends_at'] ?? ''}'),
    yourBid: json['your_bid'] == null ? null : jsonInt(json['your_bid']),
  );

  final int index;
  final String clue;
  final DateTime? endsAt;
  final int? yourBid;
}

@immutable
class ResolvedLot {
  const ResolvedLot({required this.index, this.winner, this.paid = 0});

  factory ResolvedLot.fromJson(Json json) => ResolvedLot(
    index: jsonInt(json['index']),
    winner: AuctionSide.parse(json['winner']),
    paid: jsonInt(json['paid']),
  );

  final int index;

  /// Null when nobody took the lot.
  final AuctionSide? winner;
  final int paid;
}

/// One viewer's sanitized view of a room, matching `AuctionMatchResource`.
@immutable
class AuctionRoom {
  const AuctionRoom({
    required this.code,
    required this.status,
    required this.you,
    required this.p1,
    required this.p2,
    this.isBotMatch = false,
    this.lotCount = kAuctionLotCount,
    this.currentLot,
    this.resolvedLots = const [],
    this.battleResult,
  });

  factory AuctionRoom.fromJson(Json json) {
    final players = json['players'] as Json;
    final lot = json['current_lot'] as Json?;
    return AuctionRoom(
      code: json['code'] as String,
      status: AuctionStatus.values.byName(json['status'] as String),
      you: AuctionSide.parse(json['you']) ?? AuctionSide.p1,
      isBotMatch: json['is_bot_match'] == true,
      p1: AuctionPlayer.fromJson(players['p1'] as Json),
      p2: AuctionPlayer.fromJson(players['p2'] as Json),
      lotCount: jsonInt(json['lot_count']),
      currentLot: lot == null ? null : AuctionLot.fromJson(lot),
      resolvedLots: [
        for (final r in (json['resolved_lots'] as List).cast<Json>())
          ResolvedLot.fromJson(r),
      ],
      battleResult: json['battle_result'] as Json?,
    );
  }

  final String code;
  final AuctionStatus status;
  final AuctionSide you;
  final bool isBotMatch;
  final AuctionPlayer p1;
  final AuctionPlayer p2;
  final int lotCount;
  final AuctionLot? currentLot;
  final List<ResolvedLot> resolvedLots;

  /// Raw `battle_result`, for the battle screen.
  final Json? battleResult;

  AuctionPlayer player(AuctionSide side) => side == AuctionSide.p1 ? p1 : p2;
  AuctionPlayer get me => player(you);
  AuctionPlayer get rival => player(you.other);

  bool get draftDone =>
      status == AuctionStatus.battle || status == AuctionStatus.finished;
}

/// What the reveal overlay shows for one resolved lot.
@immutable
class LotReveal {
  const LotReveal({
    required this.lotIndex,
    required this.pick,
    required this.wonByYou,
    required this.yourBid,
    required this.rivalBid,
  });

  final int lotIndex;
  final AuctionPick pick;
  final bool wonByYou;
  final int yourBid;

  /// Null when the server does not disclose it (the losing bid).
  final int? rivalBid;
}

/// The lot that [next] newly resolved by bidding, or null if none.
///
/// Lots auto-awarded after a squad fills also appear in `resolvedLots`; only
/// the first new one was actually bid on.
LotReveal? revealBetween(
  AuctionRoom prev,
  AuctionRoom next, {
  required int myBid,
  int? rivalBid,
}) {
  if (next.resolvedLots.length <= prev.resolvedLots.length) return null;
  final lot = next.resolvedLots[prev.resolvedLots.length];
  final winner = lot.winner;
  if (winner == null) return null;

  final slot = prev.player(winner).squad.length;
  final squad = next.player(winner).squad;
  if (slot >= squad.length) return null;

  final wonByYou = winner == next.you;
  return LotReveal(
    lotIndex: lot.index,
    pick: squad[slot],
    wonByYou: wonByYou,
    yourBid: wonByYou ? lot.paid : myBid,
    rivalBid: wonByYou ? rivalBid : lot.paid,
  );
}
