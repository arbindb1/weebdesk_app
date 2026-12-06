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

typedef _MockTrivia = ({String prompt, String answer, List<String> decoys});

const List<_MockTrivia> _trivia = [
  (
    prompt: 'Which anime opens with "Guren no Yumiya"?',
    answer: 'Attack on Titan',
    decoys: ['Fire Force', 'Blue Exorcist', 'Black Clover'],
  ),
  (
    prompt: 'Which anime opening is "Tank!"?',
    answer: 'Cowboy Bebop',
    decoys: ['Trigun', 'Samurai Champloo', 'Outlaw Star'],
  ),
  (
    prompt: 'Which anime opening is "Gurenge"?',
    answer: 'Demon Slayer',
    decoys: ['Jujutsu Kaisen', 'Bleach', 'Dororo'],
  ),
  (
    prompt: 'Which anime opening is "A Cruel Angel\'s Thesis"?',
    answer: 'Neon Genesis Evangelion',
    decoys: ['Ghost in the Shell', 'Macross Plus', 'Vision of Escaflowne'],
  ),
  (
    prompt: 'Which anime opening is "Unravel"?',
    answer: 'Tokyo Ghoul',
    decoys: ['Parasyte', 'Psycho-Pass', 'Elfen Lied'],
  ),
  (
    prompt: 'Which anime follows the Elric brothers?',
    answer: 'Fullmetal Alchemist',
    decoys: ['Soul Eater', 'Magi', 'Seven Deadly Sins'],
  ),
  (
    prompt: 'Which anime stars a notebook that kills by name?',
    answer: 'Death Note',
    decoys: ['Another', 'Monster', 'Future Diary'],
  ),
  (
    prompt: 'Which anime features Hunter exams and Gon Freecss?',
    answer: 'Hunter x Hunter',
    decoys: ['Yu Yu Hakusho', 'Fairy Tail', 'Toriko'],
  ),
  (
    prompt: 'Which anime stars a teacher with a blindfold named Gojo?',
    answer: 'Jujutsu Kaisen',
    decoys: ['Bleach', 'Noragami', 'Chainsaw Man'],
  ),
  (
    prompt: 'Which anime is about a boy chasing the One Piece treasure?',
    answer: 'One Piece',
    decoys: ['Fairy Tail', 'Naruto', 'Black Lagoon'],
  ),
  (
    prompt: 'Which anime stars a boy who sealed a nine-tailed fox?',
    answer: 'Naruto',
    decoys: ['Inuyasha', 'Bleach', 'Fire Force'],
  ),
  (
    prompt: 'Which anime stars Saitama, a hero who wins in one punch?',
    answer: 'One Punch Man',
    decoys: ['Mob Psycho 100', 'Hero Academy', 'Tower of God'],
  ),
];

/// Offline batch: 15 quotes plus 12 trivia questions (27 total), shuffled.
/// Quote decoys are other quote titles; trivia carries its own decoys.
/// Prompts are unique, so no question repeats back to back.
List<BlitzQuestion> buildMockBlitzBatch(Random random) {
  final titles = _quotes.map((q) => q.title).toList(growable: false);

  BlitzQuestion build(
    int i, {
    required String prompt,
    String? speaker,
    required String answer,
    required List<String> decoyPool,
  }) {
    final decoys = decoyPool.where((t) => t != answer).toSet().toList()
      ..shuffle(random);
    final choices = [answer, ...decoys.take(BlitzQuestion.choiceCount - 1)]
      ..shuffle(random);
    return BlitzQuestion(
      id: 'mock-$i',
      quote: prompt,
      speaker: speaker,
      choices: List.unmodifiable(choices),
      correctIndex: choices.indexOf(answer),
    );
  }

  final all = <BlitzQuestion Function(int)>[
    for (final q in _quotes)
      (i) => build(
        i,
        prompt: q.quote,
        speaker: q.speaker,
        answer: q.title,
        decoyPool: titles,
      ),
    for (final q in _trivia)
      (i) => build(i, prompt: q.prompt, answer: q.answer, decoyPool: q.decoys),
  ]..shuffle(random);

  return [for (final (i, make) in all.indexed) make(i)];
}
