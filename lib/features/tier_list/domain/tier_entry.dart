import '../../../core/network/json.dart';
import 'tier_rank.dart';

/// One ranked anime as the API stores it: `{tier, anime_id}`.
class TierEntry {
  const TierEntry({required this.rank, required this.animeId});

  factory TierEntry.fromJson(Json json) => TierEntry(
    rank: TierRank.values.firstWhere(
      (r) => r.label == json['tier'],
      orElse: () => TierRank.f,
    ),
    animeId: jsonInt(json['anime_id']),
  );

  final TierRank rank;
  final int animeId;

  Json toJson() => {'tier': rank.label, 'anime_id': animeId};
}
