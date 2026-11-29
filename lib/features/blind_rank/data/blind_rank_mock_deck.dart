import 'dart:math';

import '../domain/blind_rank_item.dart';
import '../domain/blind_rank_round.dart';

/// Offline deck used when the API is unreachable or returns too few items.
/// Text-only, so a round never waits on images.
class BlindRankMockDeck {
  BlindRankMockDeck({Random? random}) : _random = random ?? Random();

  final Random _random;

  List<BlindRankItem> draw(BlindRankKind kind) {
    final pool = [...(kind == BlindRankKind.anime ? _anime : _characters)]
      ..shuffle(_random);
    return pool.take(BlindRankRound.slotCount).toList();
  }

  static const List<BlindRankItem> _anime = [
    BlindRankItem(id: 'm-a1', title: 'Fullmetal Alchemist: Brotherhood'),
    BlindRankItem(id: 'm-a2', title: 'Frieren: Beyond Journey\'s End'),
    BlindRankItem(id: 'm-a3', title: 'Steins;Gate'),
    BlindRankItem(id: 'm-a4', title: 'Attack on Titan'),
    BlindRankItem(id: 'm-a5', title: 'Cowboy Bebop'),
    BlindRankItem(id: 'm-a6', title: 'Hunter x Hunter (2011)'),
    BlindRankItem(id: 'm-a7', title: 'Mob Psycho 100'),
    BlindRankItem(id: 'm-a8', title: 'Neon Genesis Evangelion'),
    BlindRankItem(id: 'm-a9', title: 'Spy x Family'),
    BlindRankItem(id: 'm-a10', title: 'Jujutsu Kaisen'),
    BlindRankItem(id: 'm-a11', title: 'Vinland Saga'),
    BlindRankItem(id: 'm-a12', title: 'Bocchi the Rock!'),
    BlindRankItem(id: 'm-a13', title: 'Death Note'),
    BlindRankItem(id: 'm-a14', title: 'Haikyu!!'),
    BlindRankItem(id: 'm-a15', title: 'One Piece'),
  ];

  static const List<BlindRankItem> _characters = [
    BlindRankItem(id: 'm-c1', title: 'Levi', subtitle: 'Attack on Titan'),
    BlindRankItem(id: 'm-c2', title: 'Frieren', subtitle: 'Frieren'),
    BlindRankItem(id: 'm-c3', title: 'Gojo Satoru', subtitle: 'Jujutsu Kaisen'),
    BlindRankItem(id: 'm-c4', title: 'Spike Spiegel', subtitle: 'Cowboy Bebop'),
    BlindRankItem(id: 'm-c5', title: 'Anya Forger', subtitle: 'Spy x Family'),
    BlindRankItem(
      id: 'm-c6',
      title: 'Killua Zoldyck',
      subtitle: 'Hunter x Hunter',
    ),
    BlindRankItem(id: 'm-c7', title: 'Okabe Rintarou', subtitle: 'Steins;Gate'),
    BlindRankItem(id: 'm-c8', title: 'Monkey D. Luffy', subtitle: 'One Piece'),
    BlindRankItem(id: 'm-c9', title: 'Light Yagami', subtitle: 'Death Note'),
    BlindRankItem(
      id: 'm-c10',
      title: 'Edward Elric',
      subtitle: 'Fullmetal Alchemist',
    ),
    BlindRankItem(id: 'm-c11', title: 'Thorfinn', subtitle: 'Vinland Saga'),
    BlindRankItem(
      id: 'm-c12',
      title: 'Hitori Gotoh',
      subtitle: 'Bocchi the Rock!',
    ),
    BlindRankItem(
      id: 'm-c13',
      title: 'Shigeo Kageyama',
      subtitle: 'Mob Psycho 100',
    ),
    BlindRankItem(id: 'm-c14', title: 'Asuka Langley', subtitle: 'Evangelion'),
    BlindRankItem(id: 'm-c15', title: 'Shoyo Hinata', subtitle: 'Haikyu!!'),
  ];
}
