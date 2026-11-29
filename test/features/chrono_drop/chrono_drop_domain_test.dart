import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/features/chrono_drop/domain/chrono_anime.dart';
import 'package:weebdesk_app/features/chrono_drop/domain/chrono_timeline.dart';
import 'package:weebdesk_app/features/chrono_drop/presentation/widgets/chrono_timeline_card.dart';

ChronoAnime anime(int year, [AnimeSeason season = AnimeSeason.spring]) =>
    ChronoAnime(
      id: '$year-${season.name}',
      title: 'Anime $year',
      year: year,
      season: season,
    );

void main() {
  test('parses the API shape and rejects unplaceable rows', () {
    final parsed = ChronoAnime.tryParse({
      'id': 5,
      'title': 'Frieren',
      'image_url': null,
      'year': '2023',
      'season': 'FALL',
    })!;
    expect(parsed.id, '5');
    expect(parsed.released, 'Fall 2023');
    expect(
      ChronoAnime.tryParse({'id': 1, 'title': 'No year', 'season': 'fall'}),
      isNull,
    );
    expect(
      ChronoAnime.tryParse({'id': 1, 'title': 'No season', 'year': 2000}),
      isNull,
    );
  });

  test('judges sides against the anchor, using seasons within a year', () {
    final timeline = ChronoTimeline.start(anime(2010, AnimeSeason.summer));
    final spring = anime(2010);
    expect(timeline.fitsSide(spring, ChronoSide.before), isTrue);
    expect(timeline.fitsSide(spring, ChronoSide.after), isFalse);

    final same = anime(2010, AnimeSeason.summer);
    expect(timeline.fitsSide(same, ChronoSide.before), isTrue);
    expect(timeline.fitsSide(same, ChronoSide.after), isTrue);
  });

  test('gaps and inserts keep the timeline chronological', () {
    final timeline = ChronoTimeline.start(
      anime(2010),
    ).insert(anime(2020)).insert(anime(2000));
    expect(timeline.entries.map((e) => e.year), [2000, 2010, 2020]);
    expect(timeline.anchor.year, 2010);

    final card = anime(2015);
    expect(
      [for (var i = 0; i <= 4; i++) timeline.fitsGap(card, i)],
      [false, false, true, false, false],
    );
    // A same-season card fits on either side of its twin.
    expect(timeline.fitsGap(anime(2010), 1), isTrue);
    expect(timeline.fitsGap(anime(2010), 2), isTrue);
  });

  test('share card highlights keep both ends and the missed card', () {
    final all = [for (var y = 1990; y < 2010; y++) anime(y)];
    for (final missed in all) {
      final picks = ChronoTimelineCard.highlights(all, missed);
      expect(picks, hasLength(ChronoTimelineCard.maxRows));
      expect(picks, containsAll({all.first, all.last, missed}));
      final years = picks.map((p) => p.year).toList();
      expect(years, [...years]..sort());
      expect(years.toSet(), hasLength(years.length));
    }
  });
}
