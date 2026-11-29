import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/trope_prompt.dart';

/// Stubbed trope prompt source; swap for a Dio-backed call once the
/// backend endpoint exists.
class RedFlagRepository {
  static const List<TropePrompt> _prompts = [
    TropePrompt(
      id: 'harem-indecision',
      animeTitle: 'Generic Harem Anime',
      description:
          'Lead can never commit to any love interest across 3 seasons.',
      isRedFlag: true,
    ),
    TropePrompt(
      id: 'found-family',
      animeTitle: 'Slice of Life Classic',
      description: 'Side characters slowly become a found family.',
      isRedFlag: false,
    ),
    TropePrompt(
      id: 'possessive-childhood-friend',
      animeTitle: 'School Drama',
      description:
          'Childhood friend monitors who the protagonist talks to.',
      isRedFlag: true,
    ),
    TropePrompt(
      id: 'mentor-sacrifice',
      animeTitle: 'Shonen Battle Series',
      description: 'Mentor sacrifices themselves to motivate the hero.',
      isRedFlag: false,
    ),
    TropePrompt(
      id: 'gaslighting-rival',
      animeTitle: 'Psychological Thriller',
      description: 'Rival rewrites events to make the lead doubt reality.',
      isRedFlag: true,
    ),
    TropePrompt(
      id: 'rival-to-friend',
      animeTitle: 'Sports Anime',
      description: 'Rival grows into a genuine training partner over time.',
      isRedFlag: false,
    ),
  ];

  List<TropePrompt> fetchPrompts() {
    final shuffled = [..._prompts]..shuffle();
    return shuffled;
  }
}

final redFlagRepositoryProvider = Provider<RedFlagRepository>((ref) {
  return RedFlagRepository();
});
