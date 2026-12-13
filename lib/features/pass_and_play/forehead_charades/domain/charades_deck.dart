import 'dart:math';

import 'charades_card.dart';

/// Deals every card once, then reshuffles and starts over.
class CharadesDeck {
  CharadesDeck(List<CharadesCard> cards, Random random)
    : assert(cards.isNotEmpty),
      _cards = List.of(cards),
      _random = random;

  final List<CharadesCard> _cards;
  final Random _random;
  final List<CharadesCard> _queue = [];
  CharadesCard? _last;

  CharadesCard next() {
    if (_queue.isEmpty) {
      _queue.addAll(_cards..shuffle(_random));
      // A fresh shuffle must not repeat the card that is on screen.
      if (_queue.length > 1 && identical(_queue.first, _last)) {
        _queue.add(_queue.removeAt(0));
      }
    }
    return _last = _queue.removeAt(0);
  }
}
