import 'dart:math';

import '../domain/imposter_models.dart';

/// Offline pool for Pass the Phone. No photos: the card shows an initial.
const List<(String, String)> _pool = [
  ('Naruto Uzumaki', 'Naruto'),
  ('Monkey D. Luffy', 'One Piece'),
  ('Son Goku', 'Dragon Ball'),
  ('Light Yagami', 'Death Note'),
  ('Eren Yeager', 'Attack on Titan'),
  ('Levi Ackerman', 'Attack on Titan'),
  ('Tanjiro Kamado', 'Demon Slayer'),
  ('Nezuko Kamado', 'Demon Slayer'),
  ('Satoru Gojo', 'Jujutsu Kaisen'),
  ('Yuji Itadori', 'Jujutsu Kaisen'),
  ('Izuku Midoriya', 'My Hero Academia'),
  ('Katsuki Bakugo', 'My Hero Academia'),
  ('Edward Elric', 'Fullmetal Alchemist'),
  ('Spike Spiegel', 'Cowboy Bebop'),
  ('Saitama', 'One Punch Man'),
  ('Rem', 'Re:Zero'),
  ('Anya Forger', 'Spy x Family'),
  ('Loid Forger', 'Spy x Family'),
  ('Denji', 'Chainsaw Man'),
  ('Power', 'Chainsaw Man'),
  ('Killua Zoldyck', 'Hunter x Hunter'),
  ('Gon Freecss', 'Hunter x Hunter'),
  ('Sailor Moon', 'Sailor Moon'),
  ('Lelouch Lamperouge', 'Code Geass'),
  ('Mikasa Ackerman', 'Attack on Titan'),
  ('Roronoa Zoro', 'One Piece'),
  ('Vegeta', 'Dragon Ball'),
  ('Ichigo Kurosaki', 'Bleach'),
  ('Asuka Langley', 'Evangelion'),
  ('Makima', 'Chainsaw Man'),
];

ImposterCharacter randomLocalCharacter(Random random, {String? exclude}) {
  final options = _pool.where((c) => c.$1 != exclude).toList();
  final pick = options[random.nextInt(options.length)];
  return ImposterCharacter(name: pick.$1, series: pick.$2);
}
