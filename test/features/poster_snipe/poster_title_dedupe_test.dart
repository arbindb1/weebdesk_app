import 'package:flutter_test/flutter_test.dart';
import 'package:weebdesk_app/core/ui/dual_anime_title.dart';
import 'package:weebdesk_app/features/poster_snipe/domain/poster_title.dart';

void main() {
  test('seasons, movies and OVAs collapse into the base anime', () {
    final out = matchPosterTitles(const [
      PosterTitle('Spy x Family Season 2'),
      PosterTitle('Spy x Family'),
      PosterTitle('Spy x Family Movie: Code: White'),
      PosterTitle('Spy Classroom'),
    ], 'spy');
    expect(out.map((e) => e.title), ['Spy x Family', 'Spy Classroom']);
    expect(out.first.displayTitle, 'Spy x Family');
  });

  test('secondary title skipped when empty or identical', () {
    expect(secondaryAnimeTitle('Naruto', 'naruto'), isNull);
    expect(secondaryAnimeTitle('Naruto', ' '), isNull);
    expect(secondaryAnimeTitle('Naruto', 'ナルト'), 'ナルト');
  });
}
