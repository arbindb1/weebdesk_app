import 'package:flutter/foundation.dart';

import '../domain/red_flag_archetype.dart';
import '../domain/scan_character.dart';
import '../domain/scan_result.dart';

@immutable
class ScannerState {
  const ScannerState({
    this.picks = const [],
    this.pool = const {},
    this.query = '',
    this.loading = true,
    this.scanning = false,
    this.loadError,
    this.scanError,
    this.result,
  });

  static const int slots = 5;

  /// A scan needs at least this many picks.
  static const int minPicks = 3;

  final List<ScanCharacter> picks;

  /// Every character fetched so far, by id.
  final Map<int, ScanCharacter> pool;
  final String query;
  final bool loading;
  final bool scanning;
  final String? loadError;
  final String? scanError;
  final ScanResult? result;

  bool get isFull => picks.length >= slots;
  bool get canScan => picks.length >= minPicks;

  bool isPicked(int id) => picks.any((c) => c.id == id);

  List<ScanCharacter> get visible => [
    for (final c in pool.values)
      if (c.matches(query)) c,
  ];

  RedFlagArchetype? get archetype =>
      result == null ? null : RedFlagArchetype.of(result!);

  ScannerState copyWith({
    List<ScanCharacter>? picks,
    Map<int, ScanCharacter>? pool,
    String? query,
    bool? loading,
    bool? scanning,
    String? Function()? loadError,
    String? Function()? scanError,
    ScanResult? result,
  }) {
    return ScannerState(
      picks: picks ?? this.picks,
      pool: pool ?? this.pool,
      query: query ?? this.query,
      loading: loading ?? this.loading,
      scanning: scanning ?? this.scanning,
      loadError: loadError == null ? this.loadError : loadError(),
      scanError: scanError == null ? this.scanError : scanError(),
      result: result ?? this.result,
    );
  }
}
