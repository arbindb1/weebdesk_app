import 'dart:math';

import '../domain/blitz_question.dart';

typedef _MockQuote = ({String quote, String speaker, String title});

const List<_MockQuote> _quotes = [
  (
    quote: "I'll take a potato chip... and eat it!",
    speaker: 'Light Yagami',
    title: 'Death Note',
  ),
  (
    quote: "I'm gonna be King of the Pirates!",
    speaker: 'Monkey D. Luffy',
    title: 'One Piece',
  ),
  (quote: "It's over 9000!", speaker: 'Vegeta', title: 'Dragon Ball Z'),
  (quote: 'Plus Ultra!', speaker: 'All Might', title: 'My Hero Academia'),
  (
    quote: "If you don't fight, you can't win!",
    speaker: 'Eren Yeager',
    title: 'Attack on Titan',
  ),
  (
    quote: "I mustn't run away.",
    speaker: 'Shinji Ikari',
    title: 'Neon Genesis Evangelion',
  ),
  (
    quote: 'See you, space cowboy...',
    speaker: 'Spike Spiegel',
    title: 'Cowboy Bebop',
  ),
  (quote: 'El Psy Kongroo.', speaker: 'Rintaro Okabe', title: 'Steins;Gate'),
  (
    quote: 'Yare yare daze.',
    speaker: 'Jotaro Kujo',
    title: "JoJo's Bizarre Adventure",
  ),
  (
    quote: 'A lesson without pain is meaningless.',
    speaker: 'Edward Elric',
    title: 'Fullmetal Alchemist: Brotherhood',
  ),
  (
    quote: 'Who the hell do you think I am?!',
    speaker: 'Kamina',
    title: 'Gurren Lagann',
  ),
  (quote: 'EXPLOSION!', speaker: 'Megumin', title: 'KonoSuba'),
  (
    quote: 'Lelouch vi Britannia commands you!',
    speaker: 'Lelouch',
    title: 'Code Geass',
  ),
  (
    quote: 'Set your heart ablaze.',
    speaker: 'Kyojuro Rengoku',
    title: 'Demon Slayer',
  ),
  (
    quote: 'You are already dead.',
    speaker: 'Kenshiro',
    title: 'Fist of the North Star',
  ),
];

/// Offline batch: all 15 quotes, shuffled, each with three distractor titles.
List<BlitzQuestion> buildMockBlitzBatch(Random random) {
  final titles = _quotes.map((q) => q.title).toList(growable: false);
  final order = [..._quotes]..shuffle(random);

  return [
    for (final (i, q) in order.indexed)
      () {
        final decoys = titles.where((t) => t != q.title).toList()
          ..shuffle(random);
        final choices = [q.title, ...decoys.take(BlitzQuestion.choiceCount - 1)]
          ..shuffle(random);
        return BlitzQuestion(
          id: 'mock-$i',
          quote: q.quote,
          speaker: q.speaker,
          choices: List.unmodifiable(choices),
          correctIndex: choices.indexOf(q.title),
        );
      }(),
  ];
}
