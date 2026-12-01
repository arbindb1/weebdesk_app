import 'package:flutter/foundation.dart';

/// One Blitz round: a 3s OP clip or an iconic quote, plus four choices.
@immutable
class BlitzQuestion {
  const BlitzQuestion({
    required this.id,
    required this.choices,
    required this.correctIndex,
    this.audioUrl,
    this.quote,
    this.speaker,
    this.imageUrl,
  });

  static const int choiceCount = 4;

  final String id;
  final String? audioUrl;
  final String? quote;

  /// Shown only after the answer is revealed; it can give the anime away.
  final String? speaker;

  /// Portrait of whoever said the quote.
  final String? imageUrl;
  final List<String> choices;
  final int correctIndex;

  bool get isAudio => audioUrl != null;
  String get answer => choices[correctIndex];

  /// Returns null for anything that cannot be played as-is.
  static BlitzQuestion? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final audio = _httpUrl(raw['audio_url']);
    final quote = _text(raw['quote']);
    final rawChoices = raw['choices'];
    final index = raw['correct_index'];
    if (audio == null && quote == null) return null;
    if (rawChoices is! List || index is! num) return null;

    final choices = rawChoices.map(_text).nonNulls.toList(growable: false);
    final i = index.toInt();
    if (choices.length != choiceCount || rawChoices.length != choiceCount) {
      return null;
    }
    if (i < 0 || i >= choiceCount) return null;

    return BlitzQuestion(
      id: '${raw['id'] ?? choices[i]}',
      audioUrl: audio,
      quote: audio == null ? quote : null,
      speaker: _text(raw['speaker']),
      imageUrl: _httpUrl(raw['image_url']),
      choices: List.unmodifiable(choices),
      correctIndex: i,
    );
  }

  static String? _text(Object? v) {
    if (v is! String) return null;
    final t = v.trim();
    return t.isEmpty ? null : t;
  }

  static String? _httpUrl(Object? v) {
    final s = _text(v);
    final uri = s == null ? null : Uri.tryParse(s);
    if (uri == null || !(uri.isScheme('http') || uri.isScheme('https'))) {
      return null;
    }
    return s;
  }
}

/// Accepts a bare list or a `{ "data": [...] }` resource envelope.
List<BlitzQuestion> parseBlitzBatch(Object? body) {
  final list = body is Map ? body['data'] : body;
  if (list is! List) return const [];
  return list.map(BlitzQuestion.tryParse).nonNulls.toList(growable: false);
}
