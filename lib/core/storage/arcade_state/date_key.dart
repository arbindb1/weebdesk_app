import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Injected clock so tests can control "now".
typedef Clock = DateTime Function();

final clockProvider = Provider<Clock>((ref) => DateTime.now);

/// Device-local calendar date as `yyyy-MM-dd`. No UTC conversion.
String dateKeyOf(DateTime time) {
  final local = time.isUtc ? time.toLocal() : time;
  String two(int v) => v.toString().padLeft(2, '0');
  return '${local.year.toString().padLeft(4, '0')}-${two(local.month)}-${two(local.day)}';
}

/// Calendar yesterday. Built from date parts (not `subtract(Duration(days: 1))`)
/// so a 23h or 25h DST day still lands on the previous date.
String yesterdayKeyOf(DateTime time) {
  final local = time.isUtc ? time.toLocal() : time;
  return dateKeyOf(DateTime(local.year, local.month, local.day - 1));
}
