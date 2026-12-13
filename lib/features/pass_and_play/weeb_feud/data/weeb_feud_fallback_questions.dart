import 'dart:math';

import '../domain/weeb_feud_question.dart';
import '../domain/weeb_feud_settings.dart';

/// Bundled surveys so the game stays playable offline. Points are made up for
/// the party game; they are not from a real poll.
const List<WeebFeudQuestion> weebFeudFallbackQuestions = [
  WeebFeudQuestion(
    id: -1,
    prompt: 'Name a shonen anime almost everyone has heard of.',
    category: 'shonen',
    difficulty: 'easy',
    answers: [
      WeebFeudAnswer(
        rank: 1,
        label: 'Naruto',
        points: 32,
        aliases: ['Naruto Shippuden'],
      ),
      WeebFeudAnswer(rank: 2, label: 'One Piece', points: 27),
      WeebFeudAnswer(
        rank: 3,
        label: 'Dragon Ball',
        points: 18,
        aliases: ['Dragon Ball Z', 'DBZ'],
      ),
      WeebFeudAnswer(
        rank: 4,
        label: 'Demon Slayer',
        points: 11,
        aliases: ['Kimetsu no Yaiba'],
      ),
      WeebFeudAnswer(
        rank: 5,
        label: 'Attack on Titan',
        points: 7,
        aliases: ['AoT', 'Shingeki no Kyojin'],
      ),
      WeebFeudAnswer(rank: 6, label: 'Bleach', points: 5),
    ],
  ),
  WeebFeudQuestion(
    id: -2,
    prompt: 'Name an anime character famous for their hair.',
    category: 'characters',
    difficulty: 'easy',
    answers: [
      WeebFeudAnswer(rank: 1, label: 'Goku', points: 30, aliases: ['Son Goku']),
      WeebFeudAnswer(
        rank: 2,
        label: 'Yugi Muto',
        points: 23,
        aliases: ['Yugi', 'Yami Yugi'],
      ),
      WeebFeudAnswer(
        rank: 3,
        label: 'Sailor Moon',
        points: 17,
        aliases: ['Usagi', 'Usagi Tsukino'],
      ),
      WeebFeudAnswer(rank: 4, label: 'Vegeta', points: 13),
      WeebFeudAnswer(
        rank: 5,
        label: 'Gojo Satoru',
        points: 10,
        aliases: ['Gojo'],
      ),
      WeebFeudAnswer(rank: 6, label: 'Naruto', points: 7),
    ],
  ),
  WeebFeudQuestion(
    id: -3,
    prompt: 'Name something that happens in a beach episode.',
    category: 'tropes_memes',
    difficulty: 'easy',
    answers: [
      WeebFeudAnswer(
        rank: 1,
        label: 'Watermelon splitting',
        points: 29,
        aliases: ['Smashing a watermelon', 'Suikawari'],
      ),
      WeebFeudAnswer(
        rank: 2,
        label: 'Beach volleyball',
        points: 24,
        aliases: ['Volleyball'],
      ),
      WeebFeudAnswer(
        rank: 3,
        label: 'Putting on sunscreen',
        points: 18,
        aliases: ['Sunscreen', 'Sun lotion'],
      ),
      WeebFeudAnswer(
        rank: 4,
        label: 'Swimsuit reveal',
        points: 14,
        aliases: ['Swimsuits', 'Bikinis'],
      ),
      WeebFeudAnswer(
        rank: 5,
        label: 'Someone cannot swim',
        points: 9,
        aliases: ['Drowning', 'Swimming lesson'],
      ),
      WeebFeudAnswer(rank: 6, label: 'Fireworks at night', points: 6),
    ],
  ),
  WeebFeudQuestion(
    id: -4,
    prompt: 'Name a sign that an anime character is about to die.',
    category: 'tropes_memes',
    difficulty: 'medium',
    answers: [
      WeebFeudAnswer(
        rank: 1,
        label: 'Talks about the future',
        points: 33,
        aliases: ['After the war', 'Makes a promise', 'Retirement plans'],
      ),
      WeebFeudAnswer(
        rank: 2,
        label: 'Sudden flashback',
        points: 28,
        aliases: ['Backstory'],
      ),
      WeebFeudAnswer(
        rank: 3,
        label: '"Go on without me"',
        points: 17,
        aliases: ['I will catch up', 'Holds off the enemy'],
      ),
      WeebFeudAnswer(
        rank: 4,
        label: 'Shows a family photo',
        points: 10,
        aliases: ['Photo', 'Locket'],
      ),
      WeebFeudAnswer(
        rank: 5,
        label: 'Finally confesses',
        points: 8,
        aliases: ['Confession'],
      ),
      WeebFeudAnswer(
        rank: 6,
        label: 'Gives away a keepsake',
        points: 4,
        aliases: ['Hands over an item'],
      ),
    ],
  ),
  WeebFeudQuestion(
    id: -5,
    prompt: 'Name an anime studio fans praise for great animation.',
    category: 'studios_culture',
    difficulty: 'medium',
    answers: [
      WeebFeudAnswer(rank: 1, label: 'Ufotable', points: 30),
      WeebFeudAnswer(
        rank: 2,
        label: 'Kyoto Animation',
        points: 24,
        aliases: ['KyoAni'],
      ),
      WeebFeudAnswer(rank: 3, label: 'MAPPA', points: 19),
      WeebFeudAnswer(
        rank: 4,
        label: 'Studio Ghibli',
        points: 14,
        aliases: ['Ghibli'],
      ),
      WeebFeudAnswer(rank: 5, label: 'Bones', points: 8),
      WeebFeudAnswer(rank: 6, label: 'Wit Studio', points: 5, aliases: ['Wit']),
    ],
  ),
  WeebFeudQuestion(
    id: -6,
    prompt: 'Name a mentor or teacher from a shonen series.',
    category: 'characters',
    difficulty: 'hard',
    answers: [
      WeebFeudAnswer(
        rank: 1,
        label: 'Kakashi Hatake',
        points: 31,
        aliases: ['Kakashi'],
      ),
      WeebFeudAnswer(
        rank: 2,
        label: 'Gojo Satoru',
        points: 26,
        aliases: ['Gojo'],
      ),
      WeebFeudAnswer(rank: 3, label: 'Jiraiya', points: 17),
      WeebFeudAnswer(rank: 4, label: 'All Might', points: 13),
      WeebFeudAnswer(
        rank: 5,
        label: 'Master Roshi',
        points: 8,
        aliases: ['Roshi', 'Muten Roshi'],
      ),
      WeebFeudAnswer(
        rank: 6,
        label: 'Silvers Rayleigh',
        points: 5,
        aliases: ['Rayleigh'],
      ),
    ],
  ),
];

/// Up to [count] bundled surveys: ones matching both filters first, then the
/// category, then the rest, so a narrow filter still fills a match. Never
/// repeats a survey, so there can be fewer than [count].
List<WeebFeudQuestion> weebFeudFallbackDeck(
  FeudCategory category,
  FeudDifficulty difficulty,
  int count,
  Random random,
) {
  int score(WeebFeudQuestion q) =>
      (category == FeudCategory.all || q.category == category.value ? 2 : 0) +
      (difficulty == FeudDifficulty.all || q.difficulty == difficulty.value
          ? 1
          : 0);

  final shuffled = [...weebFeudFallbackQuestions]..shuffle(random);
  return [
    for (var s = 3; s >= 0; s--) ...shuffled.where((q) => score(q) == s),
  ].take(count).toList();
}
