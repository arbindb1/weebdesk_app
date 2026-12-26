import 'package:flutter_test/flutter_test.dart';
import 'package:weebdesk_app/features/matches/domain/match_models.dart';
import 'package:weebdesk_app/features/passport/domain/guild_license_snapshot.dart';
import 'package:weebdesk_app/features/progression/domain/player_progression.dart';

void main() {
  test('progression parses missing Elo fields safely', () {
    final p = PlayerProgression.fromJson({'xp': 5});
    expect(p.peakElo, 0);
    expect(p.eloBracket, isNull);
  });

  test('progression parses Elo fields', () {
    final p = PlayerProgression.fromJson({
      'peak_elo': 1420,
      'ranked_wins': 3,
      'elo_bracket': {'key': 'k', 'name': 'Guild Veteran', 'min_elo': 1200},
    });
    expect(p.peakElo, 1420);
    expect(p.eloBracket!.name, 'Guild Veteran');
    expect(p.eloBracket!.isMax, isTrue);
  });

  test('legacy guild license metadata keeps defaults', () {
    final s = GuildLicenseSnapshot.fromMetadataJson({'rank': 'B'});
    expect(s.peakElo, 0);
    expect(s.eloBracketName, '');
  });

  test('history page and opponent parse', () {
    final page = PaginatedMatchHistory.fromJson({
      'data': [
        {
          'match_id': 'a',
          'game_type': 'pvp_1v1',
          'mode': 'pvp_1v1',
          'is_ranked': true,
          'result': 'win',
          'elo_delta': 18,
          'opponent': {'display_name': 'Rival'},
        },
      ],
      'meta': {'current_page': 1, 'last_page': 2},
    });
    expect(page.hasMore, isTrue);
    expect(page.items.single.result, MatchResult.win);
    expect(page.items.single.opponent!.displayName, 'Rival');
  });

  test('topPercent is safe', () {
    expect(const MyEloRank(rank: 5, totalPlayers: 0).topPercent, isNull);
    expect(const MyEloRank(rank: 5, totalPlayers: 100).topPercent, 5);
  });
}
