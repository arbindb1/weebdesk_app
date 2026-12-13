enum CharadesAction { correct, pass }

/// Turns accelerometer z readings (m/s²) into one action per nod.
///
/// z is positive when the screen faces the ceiling and negative when it faces
/// the floor, on both Android and iOS (`sensors_plus` flips the iOS sign).
class TiltDetector {
  /// Past this, in either direction, the phone counts as tilted.
  static const double threshold = 6.5;

  /// Within this the phone is back upright and the next tilt is allowed.
  static const double neutral = 3.0;

  bool _armed = false;

  /// Ignores tilts until the phone is upright again.
  void lock() => _armed = false;

  /// [busy] is true while the feedback flash is showing.
  CharadesAction? read(double z, {bool busy = false}) {
    if (busy) return null;
    if (!_armed) {
      _armed = z.abs() < neutral;
      return null;
    }
    if (z.abs() <= threshold) return null;
    _armed = false;
    // Screen to the floor = got it; screen to the ceiling = skip.
    return z < 0 ? CharadesAction.correct : CharadesAction.pass;
  }
}
