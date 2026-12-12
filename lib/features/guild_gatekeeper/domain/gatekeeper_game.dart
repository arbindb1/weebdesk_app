import '../data/gatekeeper_pool.dart';

/// Pure shift state: score, lives, combo. No timers, no UI.
class GatekeeperGame {
  GatekeeperGame({VisitorDealer? dealer}) : _dealer = dealer ?? VisitorDealer() {
    visitor = _dealer.next();
  }

  static const int startLives = 3;
  static const int basePoints = 10;
  static const int maxMultiplier = 5;

  final VisitorDealer _dealer;

  late Visitor visitor;
  int score = 0;
  int lives = startLives;
  int streak = 0;
  int correct = 0;
  int decisions = 0;

  /// x1 -> x2 after 3 in a row, x3 after 6, up to x5.
  int get multiplier => (1 + streak ~/ 3).clamp(1, maxMultiplier);

  bool get isOver => lives <= 0;

  int get accuracyPercent =>
      decisions == 0 ? 0 : (correct * 100 / decisions).round();

  /// Judges the current visitor. Returns true when the call was right.
  bool judge({required bool approve}) {
    final right = approve != visitor.isForged;
    decisions++;
    if (right) {
      score += basePoints * multiplier;
      correct++;
      streak++;
    } else {
      lives--;
      streak = 0;
    }
    return right;
  }

  void nextVisitor() => visitor = _dealer.next();
}
