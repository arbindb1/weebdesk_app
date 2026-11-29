import 'package:flutter/foundation.dart';

import 'blind_rank_item.dart';

/// Pure Blind Rank 5 game state: items are dealt one at a time and each must
/// be locked into an empty slot before the next is revealed. No take-backs.
@immutable
class BlindRankRound {
  const BlindRankRound._(this.items, this.slots, this.dealt);

  /// Deals the first [slotCount] of [items].
  factory BlindRankRound.deal(List<BlindRankItem> items) {
    if (items.length < slotCount) {
      throw ArgumentError.value(items.length, 'items', 'Need $slotCount');
    }
    return BlindRankRound._(
      List.unmodifiable(items.take(slotCount)),
      List.unmodifiable(List<BlindRankItem?>.filled(slotCount, null)),
      0,
    );
  }

  static const int slotCount = 5;

  final List<BlindRankItem> items;

  /// Index 0 is rank #1.
  final List<BlindRankItem?> slots;

  /// How many items have been locked in.
  final int dealt;

  /// The item waiting to be placed, or null once every slot is filled.
  BlindRankItem? get current => dealt < items.length ? items[dealt] : null;

  bool get isComplete => current == null;

  bool isOpen(int slot) => slot >= 0 && slot < slotCount && slots[slot] == null;

  /// Locks [current] into [slot]. Returns null if the slot is taken, out of
  /// range, or the round is over.
  BlindRankRound? lockIn(int slot) {
    final item = current;
    if (item == null || !isOpen(slot)) return null;
    final next = [...slots]..[slot] = item;
    return BlindRankRound._(items, List.unmodifiable(next), dealt + 1);
  }

  /// Final order, #1 first. Only valid when [isComplete].
  List<BlindRankItem> get ranking => List.unmodifiable(slots.nonNulls);
}
