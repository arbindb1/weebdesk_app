import '../domain/bomb_prompt.dart';
import '../domain/bomb_settings.dart';

/// Bundled deck for offline play: five prompts per category. Negative ids keep
/// them apart from server rows.
const List<BombPrompt> bombFallbackPrompts = [
  _P(-1, 'Name a shonen protagonist!', 'shonen', 'easy'),
  _P(-2, 'Name a Straw Hat pirate!', 'shonen', 'easy'),
  _P(-3, 'Name a jutsu from Naruto!', 'shonen', 'medium'),
  _P(-4, 'Name a Demon Slayer breathing style!', 'shonen', 'medium'),
  _P(-5, 'Name a captain from the Bleach Gotei 13!', 'shonen', 'hard'),
  _P(-6, 'Name a character with white hair!', 'characters', 'easy'),
  _P(-7, 'Name a character who wears glasses!', 'characters', 'easy'),
  _P(-8, 'Name a famous anime villain!', 'characters', 'medium'),
  _P(-9, 'Name a character who uses a sword!', 'characters', 'medium'),
  _P(-10, 'Name a mentor who does not survive!', 'characters', 'hard'),
  _P(-11, 'Name an anime set in a high school!', 'studios_tropes', 'easy'),
  _P(-12, 'Name an isekai anime!', 'studios_tropes', 'easy'),
  _P(-13, 'Name a Studio Ghibli film!', 'studios_tropes', 'medium'),
  _P(-14, 'Name an anime by Kyoto Animation!', 'studios_tropes', 'medium'),
  _P(-15, 'Name an anime by studio MAPPA!', 'studios_tropes', 'hard'),
  _P(-16, 'Name a mecha anime!', 'hardcore', 'medium'),
  _P(-17, 'Name a Japanese voice actor!', 'hardcore', 'medium'),
  _P(-18, 'Name an anime from before the year 2000!', 'hardcore', 'medium'),
  _P(-19, 'Name an anime director!', 'hardcore', 'hard'),
  _P(-20, 'Name an anime opening AND the band behind it!', 'hardcore', 'hard'),
];

/// Positional shorthand that keeps the table above readable.
class _P extends BombPrompt {
  const _P(int id, String prompt, String category, String difficulty)
    : super(id: id, prompt: prompt, category: category, difficulty: difficulty);
}

/// Applies the setup filters. A difficulty that would leave fewer than three
/// cards is ignored, so the small offline deck never loops on one prompt.
List<BombPrompt> bombFallbackDeck(
  BombCategory category,
  BombDifficulty difficulty,
) {
  final inCategory = [
    for (final p in bombFallbackPrompts)
      if (category == BombCategory.all || p.category == category.value) p,
  ];
  if (difficulty == BombDifficulty.all) return inCategory;
  final matching = [
    for (final p in inCategory)
      if (p.difficulty == difficulty.value) p,
  ];
  return matching.length >= 3 ? matching : inCategory;
}
