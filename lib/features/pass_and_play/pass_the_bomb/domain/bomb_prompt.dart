import 'package:flutter/foundation.dart';

import '../../../../core/network/json.dart';

@immutable
class BombPrompt {
  const BombPrompt({
    required this.id,
    required this.prompt,
    required this.categoryTag,
    required this.difficulty,
    this.exampleAnswers = const [],
    this.minFuseSeconds = 12,
    this.maxFuseSeconds = 28,
  });

  factory BombPrompt.fromJson(Json json) => BombPrompt(
    id: '${json['id']}',
    prompt: json['prompt'] as String,
    categoryTag: '${json['category_tag'] ?? ''}',
    difficulty: '${json['difficulty'] ?? ''}',
    exampleAnswers: [
      for (final answer in (json['example_answers'] as List?) ?? []) '$answer',
    ],
    minFuseSeconds: jsonInt(json['min_fuse_seconds']),
    maxFuseSeconds: jsonInt(json['max_fuse_seconds']),
  );

  final String id;
  final String prompt;
  final String categoryTag;
  final String difficulty;

  /// Accepted answers, for whoever is judging.
  final List<String> exampleAnswers;
  final int minFuseSeconds;
  final int maxFuseSeconds;

  BombPrompt withFuse(int min, int max) => BombPrompt(
    id: id,
    prompt: prompt,
    categoryTag: categoryTag,
    difficulty: difficulty,
    exampleAnswers: exampleAnswers,
    minFuseSeconds: min,
    maxFuseSeconds: max,
  );
}
