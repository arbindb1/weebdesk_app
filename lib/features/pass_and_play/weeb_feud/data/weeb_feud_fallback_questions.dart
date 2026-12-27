import 'dart:math';

import '../domain/feud_board.dart';

/// Bundled surveys so the game stays playable offline. Points are made up for
/// the party game; they are not from a real poll.
const List<FeudBoard> weebFeudFallbackQuestions = [
  FeudBoard(
    boardId: 'offline-1',
    question: 'Name a shonen anime almost everyone has heard of.',
    categoryTag: 'shonen',
    answers: [
      FeudAnswer(
        rank: 1,
        text: 'Naruto',
        points: 32,
        aliases: ['Naruto Shippuden'],
      ),
      FeudAnswer(rank: 2, text: 'One Piece', points: 27),
      FeudAnswer(
        rank: 3,
        text: 'Dragon Ball',
        points: 18,
        aliases: ['Dragon Ball Z', 'DBZ'],
      ),
      FeudAnswer(
        rank: 4,
        text: 'Demon Slayer',
        points: 11,
        aliases: ['Kimetsu no Yaiba'],
      ),
      FeudAnswer(
        rank: 5,
        text: 'Attack on Titan',
        points: 7,
        aliases: ['AoT', 'Shingeki no Kyojin'],
      ),
      FeudAnswer(rank: 6, text: 'Bleach', points: 5),
    ],
  ),
  FeudBoard(
    boardId: 'offline-2',
    question: 'Name an anime character famous for their hair.',
    categoryTag: 'characters',
    answers: [
      FeudAnswer(rank: 1, text: 'Goku', points: 30, aliases: ['Son Goku']),
      FeudAnswer(
        rank: 2,
        text: 'Yugi Muto',
        points: 23,
        aliases: ['Yugi', 'Yami Yugi'],
      ),
      FeudAnswer(
        rank: 3,
        text: 'Sailor Moon',
        points: 17,
        aliases: ['Usagi', 'Usagi Tsukino'],
      ),
      FeudAnswer(rank: 4, text: 'Vegeta', points: 13),
      FeudAnswer(rank: 5, text: 'Gojo Satoru', points: 10, aliases: ['Gojo']),
      FeudAnswer(rank: 6, text: 'Naruto', points: 7),
    ],
  ),
  FeudBoard(
    boardId: 'offline-3',
    question: 'Name something that happens in a beach episode.',
    categoryTag: 'tropes_memes',
    answers: [
      FeudAnswer(
        rank: 1,
        text: 'Watermelon splitting',
        points: 29,
        aliases: ['Smashing a watermelon', 'Suikawari'],
      ),
      FeudAnswer(
        rank: 2,
        text: 'Beach volleyball',
        points: 24,
        aliases: ['Volleyball'],
      ),
      FeudAnswer(
        rank: 3,
        text: 'Putting on sunscreen',
        points: 18,
        aliases: ['Sunscreen', 'Sun lotion'],
      ),
      FeudAnswer(
        rank: 4,
        text: 'Swimsuit reveal',
        points: 14,
        aliases: ['Swimsuits', 'Bikinis'],
      ),
      FeudAnswer(
        rank: 5,
        text: 'Someone cannot swim',
        points: 9,
        aliases: ['Drowning', 'Swimming lesson'],
      ),
      FeudAnswer(rank: 6, text: 'Fireworks at night', points: 6),
    ],
  ),
  FeudBoard(
    boardId: 'offline-4',
    question: 'Name a sign that an anime character is about to die.',
    categoryTag: 'tropes_memes',
    answers: [
      FeudAnswer(
        rank: 1,
        text: 'Talks about the future',
        points: 33,
        aliases: ['After the war', 'Makes a promise', 'Retirement plans'],
      ),
      FeudAnswer(
        rank: 2,
        text: 'Sudden flashback',
        points: 28,
        aliases: ['Backstory'],
      ),
      FeudAnswer(
        rank: 3,
        text: '"Go on without me"',
        points: 17,
        aliases: ['I will catch up', 'Holds off the enemy'],
      ),
      FeudAnswer(
        rank: 4,
        text: 'Shows a family photo',
        points: 10,
        aliases: ['Photo', 'Locket'],
      ),
      FeudAnswer(
        rank: 5,
        text: 'Finally confesses',
        points: 8,
        aliases: ['Confession'],
      ),
      FeudAnswer(
        rank: 6,
        text: 'Gives away a keepsake',
        points: 4,
        aliases: ['Hands over an item'],
      ),
    ],
  ),
  FeudBoard(
    boardId: 'offline-5',
    question: 'Name an anime studio fans praise for great animation.',
    categoryTag: 'studios_culture',
    answers: [
      FeudAnswer(rank: 1, text: 'Ufotable', points: 30),
      FeudAnswer(
        rank: 2,
        text: 'Kyoto Animation',
        points: 24,
        aliases: ['KyoAni'],
      ),
      FeudAnswer(rank: 3, text: 'MAPPA', points: 19),
      FeudAnswer(
        rank: 4,
        text: 'Studio Ghibli',
        points: 14,
        aliases: ['Ghibli'],
      ),
      FeudAnswer(rank: 5, text: 'Bones', points: 8),
      FeudAnswer(rank: 6, text: 'Wit Studio', points: 5, aliases: ['Wit']),
    ],
  ),
  FeudBoard(
    boardId: 'offline-6',
    question: 'Name a mentor or teacher from a shonen series.',
    categoryTag: 'characters',
    answers: [
      FeudAnswer(
        rank: 1,
        text: 'Kakashi Hatake',
        points: 31,
        aliases: ['Kakashi'],
      ),
      FeudAnswer(rank: 2, text: 'Gojo Satoru', points: 26, aliases: ['Gojo']),
      FeudAnswer(rank: 3, text: 'Jiraiya', points: 17),
      FeudAnswer(rank: 4, text: 'All Might', points: 13),
      FeudAnswer(
        rank: 5,
        text: 'Master Roshi',
        points: 8,
        aliases: ['Roshi', 'Muten Roshi'],
      ),
      FeudAnswer(
        rank: 6,
        text: 'Silvers Rayleigh',
        points: 5,
        aliases: ['Rayleigh'],
      ),
    ],
  ),
];

/// A shuffled match, with the server's escalating multipliers.
List<FeudBoard> weebFeudFallbackDeck(int rounds, Random random) {
  final shuffled = [...weebFeudFallbackQuestions]..shuffle(random);
  return [
    for (final (i, board) in shuffled.take(rounds).indexed)
      board.withMultiplier(feudMultipliers[i]),
  ];
}
