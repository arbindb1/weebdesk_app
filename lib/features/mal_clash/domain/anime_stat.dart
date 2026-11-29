class AnimeStat {
  const AnimeStat({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.score,
    required this.members,
    required this.episodes,
  });

  final String id;
  final String title;
  final String imageUrl;
  final double score;
  final int members;
  final int episodes;

  factory AnimeStat.fromJson(Map<String, dynamic> json) {
    return AnimeStat(
      id: json['id'] as String,
      title: json['title'] as String,
      imageUrl: json['imageUrl'] as String,
      score: (json['score'] as num).toDouble(),
      members: json['members'] as int,
      episodes: json['episodes'] as int,
    );
  }
}
