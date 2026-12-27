import 'package:flutter/foundation.dart';

import '../../../../core/network/json.dart';

/// Round score ladder, the same as the server's.
const List<int> feudMultipliers = [1, 1, 2, 3, 3];

@immutable
class FeudAnswer {
  const FeudAnswer({
    required this.rank,
    required this.text,
    required this.points,
    this.aliases = const [],
  });

  factory FeudAnswer.fromJson(Json json) => FeudAnswer(
    rank: jsonInt(json['rank']),
    text: json['text'] as String,
    points: jsonInt(json['points']),
    aliases: [for (final alias in (json['aliases'] as List?) ?? []) '$alias'],
  );

  /// Ordered by rank; a board shows at most [limit].
  static List<FeudAnswer> listFrom(Object? rows, {required int limit}) {
    final answers = [
      for (final row in ((rows as List?) ?? []).cast<Json>())
        FeudAnswer.fromJson(row),
    ]..sort((a, b) => a.rank.compareTo(b.rank));
    return answers.take(limit).toList();
  }

  final int rank;
  final String text;
  final int points;

  /// Other spellings the host should also accept.
  final List<String> aliases;
}

@immutable
class FeudBoard {
  const FeudBoard({
    required this.boardId,
    required this.question,
    required this.categoryTag,
    required this.answers,
    this.multiplier = 1,
  });

  factory FeudBoard.fromJson(Json json) => FeudBoard(
    boardId: '${json['board_id']}',
    question: json['question'] as String,
    categoryTag: '${json['category_tag'] ?? ''}',
    multiplier: json['multiplier'] == null ? 1 : jsonInt(json['multiplier']),
    answers: FeudAnswer.listFrom(json['answers'], limit: boardSize),
  );

  static const int boardSize = 8;

  final String boardId;
  final String question;
  final String categoryTag;
  final int multiplier;
  final List<FeudAnswer> answers;

  FeudBoard withMultiplier(int multiplier) => FeudBoard(
    boardId: boardId,
    question: question,
    categoryTag: categoryTag,
    answers: answers,
    multiplier: multiplier,
  );
}

@immutable
class FastMoneyQuestion {
  const FastMoneyQuestion({required this.question, required this.answers});

  factory FastMoneyQuestion.fromJson(Json json) => FastMoneyQuestion(
    question: json['question'] as String,
    answers: FeudAnswer.listFrom(json['answers'], limit: FeudBoard.boardSize),
  );

  final String question;
  final List<FeudAnswer> answers;
}

/// One match's worth of boards, plus the optional finale.
@immutable
class FeudBoardSet {
  const FeudBoardSet({required this.boards, this.fastMoney = const []});

  factory FeudBoardSet.fromJson(Json json) => FeudBoardSet(
    boards: [
      for (final row in (json['boards'] as List).cast<Json>())
        FeudBoard.fromJson(row),
    ].where((b) => b.answers.isNotEmpty).toList(),
    fastMoney: [
      for (final row in ((json['fast_money'] as List?) ?? []).cast<Json>())
        FastMoneyQuestion.fromJson(row),
    ].where((q) => q.answers.isNotEmpty).toList(),
  );

  final List<FeudBoard> boards;
  final List<FastMoneyQuestion> fastMoney;
}
