import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/anime_stat.dart';

/// Stubbed anime stat source. Swap the in-memory list for a Dio call once
/// the backend endpoint exists; the public API shape stays the same.
class MalClashRepository {
  static const List<AnimeStat> _pool = [
    AnimeStat(
      id: 'fma-brotherhood',
      title: 'Fullmetal Alchemist: Brotherhood',
      imageUrl: 'https://cdn.myanimelist.net/images/anime/1223/96541.jpg',
      score: 9.1,
      members: 3400000,
      episodes: 64,
    ),
    AnimeStat(
      id: 'steins-gate',
      title: 'Steins;Gate',
      imageUrl: 'https://cdn.myanimelist.net/images/anime/5/73199.jpg',
      score: 9.07,
      members: 2500000,
      episodes: 24,
    ),
    AnimeStat(
      id: 'attack-on-titan',
      title: 'Attack on Titan',
      imageUrl: 'https://cdn.myanimelist.net/images/anime/10/47347.jpg',
      score: 8.54,
      members: 3900000,
      episodes: 25,
    ),
    AnimeStat(
      id: 'death-note',
      title: 'Death Note',
      imageUrl: 'https://cdn.myanimelist.net/images/anime/9/9453.jpg',
      score: 8.62,
      members: 4000000,
      episodes: 37,
    ),
    AnimeStat(
      id: 'one-punch-man',
      title: 'One Punch Man',
      imageUrl: 'https://cdn.myanimelist.net/images/anime/12/76049.jpg',
      score: 8.49,
      members: 3300000,
      episodes: 12,
    ),
    AnimeStat(
      id: 'violet-evergarden',
      title: 'Violet Evergarden',
      imageUrl: 'https://cdn.myanimelist.net/images/anime/1795/95088.jpg',
      score: 8.67,
      members: 1100000,
      episodes: 13,
    ),
  ];

  Future<(AnimeStat, AnimeStat)> fetchRandomPair() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final random = Random();
    final shuffled = [..._pool]..shuffle(random);
    return (shuffled[0], shuffled[1]);
  }
}

final malClashRepositoryProvider = Provider<MalClashRepository>((ref) {
  return MalClashRepository();
});
