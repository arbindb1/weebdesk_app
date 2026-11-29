import 'package:flutter/foundation.dart';

import '../../../core/network/json.dart';

/// One opening-theme clip. Stage 0, 1, 2 -> 1s, 2s, 4s.
@immutable
class DropClip {
  const DropClip({required this.url, required this.durationMs});

  factory DropClip.fromJson(Json json) => DropClip(
    url: json['url'] as String,
    durationMs: jsonInt(json['duration_ms']),
  );

  final String url;
  final int durationMs;

  /// Label only; real playback length comes from the file.
  String get label => '${(durationMs / 1000).round()}s';
}

enum ClueType { zoomedFrame, silhouette, metadata }

/// A visual or text hint unlocked after the clips run out.
@immutable
class DropClue {
  const DropClue({
    required this.type,
    required this.label,
    this.value,
    this.imageUrl,
    this.zoom = 3,
  });

  /// Unknown types and image clues without an image fall back to metadata.
  factory DropClue.fromJson(Json json) {
    final imageUrl = json['image_url'] as String?;
    final type = switch (json['type']) {
      'zoomed_frame' when imageUrl != null => ClueType.zoomedFrame,
      'silhouette' when imageUrl != null => ClueType.silhouette,
      _ => ClueType.metadata,
    };
    return DropClue(
      type: type,
      label: json['label'] as String? ?? 'Hint',
      value: json['value'] as String?,
      imageUrl: imageUrl,
      zoom: (json['zoom'] as num?)?.toDouble() ?? 3,
    );
  }

  final ClueType type;
  final String label;
  final String? value;
  final String? imageUrl;

  /// Client-side scale for [ClueType.zoomedFrame].
  final double zoom;
}

@immutable
class DropAnswer {
  const DropAnswer({required this.title, this.imageUrl});

  static DropAnswer? maybeFromJson(Object? json) {
    if (json is! Map || json['title'] is! String) return null;
    return DropAnswer(
      title: json['title'] as String,
      imageUrl: json['image_url'] as String?,
    );
  }

  final String title;
  final String? imageUrl;
}

/// Today's puzzle from `GET /api/v1/arcade/daily-drop`.
@immutable
class DailyDropPuzzle {
  const DailyDropPuzzle({
    required this.id,
    required this.number,
    required this.clips,
    required this.clues,
    required this.maxGuesses,
    this.answer,
  });

  factory DailyDropPuzzle.fromJson(Json json) {
    final clips =
        (json['clips'] as List).cast<Json>().map(DropClip.fromJson).toList()
          ..sort((a, b) => a.durationMs.compareTo(b.durationMs));
    final clues = ((json['clues'] as List?) ?? const [])
        .cast<Json>()
        .map(DropClue.fromJson)
        .toList();
    // No clips means a picture/text-clue puzzle; it still needs something.
    if (clips.isEmpty && clues.isEmpty) {
      throw const FormatException('Puzzle has no clips or clues');
    }
    final fallbackMax = clips.length + clues.length;
    return DailyDropPuzzle(
      id: '${json['id']}',
      number: jsonInt(json['number']),
      clips: List.unmodifiable(clips.take(3)),
      clues: List.unmodifiable(clues),
      maxGuesses: json['max_guesses'] == null
          ? fallbackMax
          : jsonInt(json['max_guesses']).clamp(1, 12),
      // Present once this guest has finished today's puzzle.
      answer: DropAnswer.maybeFromJson(json['answer']),
    );
  }

  final String id;

  /// Public puzzle number (#123); 0 when the server omits it.
  final int number;
  final List<DropClip> clips;
  final List<DropClue> clues;
  final int maxGuesses;
  final DropAnswer? answer;

  @override
  bool operator ==(Object other) => other is DailyDropPuzzle && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// Response of `POST /api/v1/arcade/daily-drop/guess`.
@immutable
class GuessResult {
  const GuessResult({required this.correct, this.answer});

  factory GuessResult.fromJson(Json json) => GuessResult(
    correct: json['correct'] == true,
    answer: DropAnswer.maybeFromJson(json['answer']),
  );

  final bool correct;

  /// Sent when the guess was correct or the last attempt.
  final DropAnswer? answer;
}
