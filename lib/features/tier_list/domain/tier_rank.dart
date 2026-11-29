import 'package:flutter/material.dart';

enum TierRank {
  s(label: 'S', color: Color(0xFFFF5252)),
  a(label: 'A', color: Color(0xFFFF9800)),
  b(label: 'B', color: Color(0xFFFFEB3B)),
  c(label: 'C', color: Color(0xFF69F0AE)),
  d(label: 'D', color: Color(0xFF40C4FF)),
  f(label: 'F', color: Color(0xFFB388FF));

  const TierRank({required this.label, required this.color});

  final String label;
  final Color color;
}
