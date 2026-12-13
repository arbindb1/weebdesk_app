import 'package:flutter/foundation.dart';

import '../../../../core/network/json.dart';

@immutable
class BombPrompt {
  const BombPrompt({
    required this.id,
    required this.prompt,
    required this.category,
    required this.difficulty,
  });

  factory BombPrompt.fromJson(Json json) => BombPrompt(
    id: jsonInt(json['id']),
    prompt: json['prompt'] as String,
    category: json['category'] as String,
    difficulty: json['difficulty'] as String,
  );

  final int id;
  final String prompt;
  final String category;
  final String difficulty;
}
