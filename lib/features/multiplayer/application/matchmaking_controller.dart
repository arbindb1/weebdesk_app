import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_error.dart';
import '../data/multiplayer_repository.dart';
import '../data/reverb_client.dart';
import '../domain/multiplayer_models.dart';
import 'reverb_providers.dart';

/// `empty`: the server's search ticket ran out with nobody to play.
enum MatchmakingPhase { idle, searching, matched, empty, error }

@immutable
class MatchmakingState {
  const MatchmakingState({
    this.phase = MatchmakingPhase.idle,
    this.room,
    this.error,
    this.startedAt,
  });

  final MatchmakingPhase phase;
  final GameRoom? room;
  final String? error;
  final DateTime? startedAt;
}

class MatchmakingController extends AutoDisposeNotifier<MatchmakingState> {
  static const Duration _pollEvery = Duration(seconds: 4);

  late MultiplayerRepository _repo;
  late ReverbClient _client;
  StreamSubscription<ReverbEvent>? _eventSub;
  Timer? _poll;
  String? _channel;

  @override
  MatchmakingState build() {
    _repo = ref.watch(multiplayerRepositoryProvider);
    _client = ref.watch(reverbClientProvider);
    ref.onDispose(() {
      final searching = state.phase == MatchmakingPhase.searching;
      _teardown();
      if (searching) unawaited(_repo.leaveQueue().catchError((_) {}));
    });
    return const MatchmakingState();
  }

  Future<void> start({required String gameType}) async {
    if (state.phase == MatchmakingPhase.searching) return;
    state = MatchmakingState(
      phase: MatchmakingPhase.searching,
      startedAt: DateTime.now(),
    );
    try {
      final ticket = await _repo.joinQueue(gameType: gameType);
      if (!_alive) return;
      if (ticket.isMatched) return _matched(ticket.room!);
      final channel = ticket.playerChannel;
      if (channel != null) {
        _channel = channel;
        _eventSub = _client.events.listen(_onEvent);
        await _client.subscribePrivate(channel);
      }
      _poll = Timer.periodic(_pollEvery, (_) => _pollStatus());
    } catch (e) {
      if (_alive) _fail(apiErrorMessage(e));
    }
  }

  bool get _alive => state.phase == MatchmakingPhase.searching;

  void _onEvent(ReverbEvent e) {
    if (e.event != 'match.found' || !_alive) return;
    unawaited(_resolveFound(e.data));
  }

  Future<void> _resolveFound(Map<String, dynamic> data) async {
    try {
      final inline = data['room'];
      if (inline is Map) {
        final room = GameRoom.fromJson(inline);
        if (room.code.isNotEmpty) return _matched(room);
      }
      final code = data['room_code'] ?? data['code'];
      if (code is String && code.isNotEmpty) {
        return _matched(await _repo.getRoom(code));
      }
      await _pollStatus();
    } catch (e) {
      debugPrint('match.found resolve failed: $e');
      await _pollStatus();
    }
  }

  Future<void> _pollStatus() async {
    if (!_alive) return;
    try {
      final t = await _repo.getQueueStatus();
      if (!_alive) return;
      if (t.isMatched) return _matched(t.room!);
      if (t.status == 'expired') {
        _teardown();
        state = const MatchmakingState(phase: MatchmakingPhase.empty);
      }
    } catch (e) {
      debugPrint('Queue status poll failed: $e');
    }
  }

  void _matched(GameRoom room) {
    if (state.phase == MatchmakingPhase.matched) return;
    _teardown();
    state = MatchmakingState(
      phase: MatchmakingPhase.matched,
      room: room,
      startedAt: state.startedAt,
    );
  }

  void _fail(String message) {
    _teardown();
    state = MatchmakingState(phase: MatchmakingPhase.error, error: message);
  }

  void _teardown() {
    _poll?.cancel();
    _poll = null;
    _eventSub?.cancel();
    _eventSub = null;
    final c = _channel;
    _channel = null;
    if (c != null) _client.unsubscribe(c);
  }

  /// Leaves the queue and stops listening.
  Future<void> cancel() async {
    final searching = state.phase == MatchmakingPhase.searching;
    _teardown();
    state = const MatchmakingState();
    if (searching) {
      try {
        await _repo.leaveQueue();
      } catch (e) {
        debugPrint('Leave queue failed: $e');
      }
    }
  }
}

final matchmakingControllerProvider =
    NotifierProvider.autoDispose<MatchmakingController, MatchmakingState>(
      MatchmakingController.new,
    );
