import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_error.dart';
import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../../core/storage/arcade_state/arcade_state_repository.dart';
import '../data/red_flag_repository.dart';
import '../domain/scan_character.dart';
import 'scanner_state.dart';

/// Pick five characters, then scan them.
class RedFlagController extends AutoDisposeNotifier<ScannerState> {
  static const Duration debounce = Duration(milliseconds: 350);

  /// The dramatic "Scanning..." beat: the result never lands sooner.
  static const Duration scanReveal = Duration(milliseconds: 1200);

  Timer? _debounce;

  /// Bumped per fetch so only the latest one settles loading and errors.
  int _fetch = 0;
  bool _disposed = false;

  @override
  ScannerState build() {
    _disposed = false;
    ref.onDispose(() {
      _disposed = true;
      _debounce?.cancel();
    });
    Future.microtask(loadCharacters);
    return const ScannerState();
  }

  RedFlagRepository get _repository => ref.read(redFlagRepositoryProvider);

  void search(String query) {
    if (query == state.query) return;
    state = state.copyWith(query: query);
    _debounce?.cancel();
    _debounce = Timer(debounce, loadCharacters);
  }

  /// Adds another batch to the pool.
  Future<void> loadCharacters() async {
    if (_disposed) return;
    final fetch = ++_fetch;
    state = state.copyWith(loading: true, loadError: () => null);
    try {
      final batch = await _repository.fetchCharacters(
        search: state.query.trim(),
      );
      if (_disposed) return;
      state = state.copyWith(
        pool: {...state.pool, for (final c in batch) c.id: c},
        loading: fetch == _fetch ? false : null,
      );
    } catch (e) {
      if (_disposed || fetch != _fetch) return;
      state = state.copyWith(
        loading: false,
        loadError: () => apiErrorMessage(e),
      );
    }
  }

  void add(ScanCharacter character) {
    if (state.scanning || state.isFull || state.isPicked(character.id)) return;
    state = state.copyWith(
      picks: [...state.picks, character],
      scanError: () => null,
    );
  }

  void remove(int id) {
    if (state.scanning) return;
    state = state.copyWith(
      picks: [
        for (final c in state.picks)
          if (c.id != id) c,
      ],
      scanError: () => null,
    );
  }

  Future<void> scan() async {
    if (state.scanning || !state.canScan) return;
    state = state.copyWith(scanning: true, scanError: () => null);
    unawaited(HapticFeedback.mediumImpact());
    try {
      final (result, _) = await (
        _repository.scan([for (final c in state.picks) c.id]),
        Future<void>.delayed(scanReveal),
      ).wait;
      if (_disposed) return;
      unawaited(HapticFeedback.mediumImpact());
      state = state.copyWith(scanning: false, result: result);
      unawaited(
        ref
            .read(arcadeStateControllerProvider.notifier)
            .saveRedFlagResult(state.archetype!.id),
      );
      unawaited(
        ref
            .read(arcadeStateRepositoryProvider)
            .setLatestRedFlagPercent(result.meter),
      );
    } catch (e) {
      if (_disposed) return;
      state = state.copyWith(
        scanning: false,
        scanError: () => apiErrorMessage(e),
      );
    }
  }

  /// Back to an empty line-up, keeping the characters already fetched.
  void restart() {
    state = ScannerState(pool: state.pool, loading: false);
  }
}

final redFlagControllerProvider =
    NotifierProvider.autoDispose<RedFlagController, ScannerState>(
      RedFlagController.new,
    );
