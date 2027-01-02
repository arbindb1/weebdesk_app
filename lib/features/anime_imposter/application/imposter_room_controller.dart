import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_error.dart';
import '../data/imposter_repository.dart';
import '../domain/imposter_models.dart';

class ImposterOnlineState {
  const ImposterOnlineState({this.room, this.busy = false, this.error});

  final ImposterRoom? room;
  final bool busy;
  final String? error;

  ImposterOnlineState copyWith({
    ImposterRoom? room,
    bool? busy,
    String? error,
    bool clearError = false,
  }) => ImposterOnlineState(
    room: room ?? this.room,
    busy: busy ?? this.busy,
    error: clearError ? null : (error ?? this.error),
  );
}

/// Owns the room session: create/join, 1.5s polling, and every action.
class ImposterRoomController extends AutoDisposeNotifier<ImposterOnlineState> {
  static const Duration pollEvery = Duration(milliseconds: 1500);

  Timer? _timer;
  bool _polling = false;
  bool _disposed = false;

  ImposterRepository get _repo => ref.read(imposterRepositoryProvider);

  @override
  ImposterOnlineState build() {
    ref.onDispose(() {
      _disposed = true;
      _timer?.cancel();
    });
    return const ImposterOnlineState();
  }

  void _startPolling() {
    _timer?.cancel();
    _timer = Timer.periodic(pollEvery, (_) => _poll());
  }

  Future<void> _poll() async {
    final room = state.room;
    if (room == null || _polling || state.busy) return;
    _polling = true;
    try {
      final next = await _repo.poll(room.code);
      if (!_disposed) {
        state = state.copyWith(room: next, clearError: true);
      }
    } on Object {
      // A missed poll is retried on the next tick.
    } finally {
      _polling = false;
    }
  }

  Future<bool> _run(Future<ImposterRoom> Function() action) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      final room = await action();
      if (_disposed) return false;
      state = state.copyWith(room: room, busy: false);
      if (_timer == null) _startPolling();
      return true;
    } on Object catch (e) {
      if (_disposed) return false;
      state = state.copyWith(busy: false, error: apiErrorMessage(e));
      return false;
    }
  }

  Future<bool> create({
    required String nickname,
    required int clueRounds,
    required bool hint,
  }) => _run(
    () => _repo.create(nickname: nickname, clueRounds: clueRounds, hint: hint),
  );

  Future<bool> join({required String code, required String nickname}) =>
      _run(() => _repo.join(code: code, nickname: nickname));

  Future<void> start() => _withRoom((c) => _repo.start(c));
  Future<void> sendClue(String word) =>
      _withRoom((c) => _repo.clue(c, word.trim()));

  /// False when the vote did not reach the server, so it can be cast again.
  Future<bool> vote(int targetId) =>
      _withRoom((c) => _repo.vote(c, targetId));
  Future<void> nextRound() => _withRoom((c) => _repo.nextRound(c));

  Future<bool> _withRoom(Future<ImposterRoom> Function(String code) call) async {
    final room = state.room;
    if (room == null) return false;
    return _run(() => call(room.code));
  }

  Future<void> leave() async {
    final room = state.room;
    _timer?.cancel();
    _timer = null;
    state = const ImposterOnlineState();
    if (room != null) await _repo.leave(room.code);
  }
}

final imposterRoomControllerProvider =
    AutoDisposeNotifierProvider<ImposterRoomController, ImposterOnlineState>(
      ImposterRoomController.new,
    );
