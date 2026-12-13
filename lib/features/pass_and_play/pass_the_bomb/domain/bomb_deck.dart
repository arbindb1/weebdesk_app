import 'dart:math';

import 'bomb_prompt.dart';

/// Deals every prompt once, then reshuffles and starts over.
class BombDeck {
  BombDeck(List<BombPrompt> prompts, Random random)
    : assert(prompts.isNotEmpty),
      _prompts = List.of(prompts),
      _random = random;

  final List<BombPrompt> _prompts;
  final Random _random;
  final List<BombPrompt> _queue = [];
  BombPrompt? _last;

  BombPrompt next() {
    if (_queue.isEmpty) {
      _queue.addAll(_prompts..shuffle(_random));
      // A fresh shuffle must not repeat the prompt that is on screen.
      if (_queue.length > 1 && identical(_queue.first, _last)) {
        _queue.add(_queue.removeAt(0));
      }
    }
    return _last = _queue.removeAt(0);
  }
}
