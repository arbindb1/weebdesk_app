import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/tier_item.dart';

/// Stubbed anime pool for the tier list builder. Swap for a Dio call once
/// the backend endpoint exists; the public API shape stays the same.
class TierListRepository {
  static const List<TierItem> _pool = [
    TierItem(
      id: 'fma-brotherhood',
      title: 'Fullmetal Alchemist: Brotherhood',
      imageUrl: 'https://cdn.myanimelist.net/images/anime/1223/96541.jpg',
    ),
    TierItem(
      id: 'steins-gate',
      title: 'Steins;Gate',
      imageUrl: 'https://cdn.myanimelist.net/images/anime/5/73199.jpg',
    ),
    TierItem(
      id: 'attack-on-titan',
      title: 'Attack on Titan',
      imageUrl: 'https://cdn.myanimelist.net/images/anime/10/47347.jpg',
    ),
    TierItem(
      id: 'death-note',
      title: 'Death Note',
      imageUrl: 'https://cdn.myanimelist.net/images/anime/9/9453.jpg',
    ),
    TierItem(
      id: 'one-punch-man',
      title: 'One Punch Man',
      imageUrl: 'https://cdn.myanimelist.net/images/anime/12/76049.jpg',
    ),
    TierItem(
      id: 'violet-evergarden',
      title: 'Violet Evergarden',
      imageUrl: 'https://cdn.myanimelist.net/images/anime/1795/95088.jpg',
    ),
  ];

  Future<List<TierItem>> fetchPool() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return _pool;
  }
}

final tierListRepositoryProvider = Provider<TierListRepository>((ref) {
  return TierListRepository();
});
