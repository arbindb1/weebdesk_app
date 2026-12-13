import 'package:flutter/foundation.dart';

import '../../../../core/network/json.dart';

@immutable
class WeebFeudAnswer {
  const WeebFeudAnswer({
    required this.rank,
    required this.label,
    required this.points,
    this.aliases = const [],
  });

  factory WeebFeudAnswer.fromJson(Json json) => WeebFeudAnswer(
    rank: jsonInt(json['rank']),
    label: json['label'] as String,
    points: jsonInt(json['points']),
    aliases: [for (final alias in (json['aliases'] as List?) ?? []) '$alias'],
  );

  final int rank;
  final String label;
  final int points;

  /// Other spellings the host should also accept.
  final List<String> aliases;
}

@immutable
class WeebFeudQuestion {
  const WeebFeudQuestion({
    required this.id,
    required this.prompt,
    required this.category,
    required this.difficulty,
    required this.answers,
  });

  /// Answers are ordered by rank; the board shows at most [boardSize].
  factory WeebFeudQuestion.fromJson(Json json) {
    final answers = [
      for (final row in (json['answers'] as List).cast<Json>())
        WeebFeudAnswer.fromJson(row),
    ]..sort((a, b) => a.rank.compareTo(b.rank));

    return WeebFeudQuestion(
      id: jsonInt(json['id']),
      prompt: json['prompt'] as String,
      category: json['category'] as String,
      difficulty: json['difficulty'] as String,
      answers: answers.take(boardSize).toList(),
    );
  }

  static const int boardSize = 6;

  final int id;
  final String prompt;
  final String category;
  final String difficulty;
  final List<WeebFeudAnswer> answers;
}
