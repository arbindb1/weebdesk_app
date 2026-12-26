import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_error.dart';
import '../data/multiplayer_repository.dart';
import '../data/reverb_client.dart';
import '../domain/multiplayer_models.dart';
import 'reverb_providers.dart';

@immutable
class RoomViewState {
  const RoomViewState({
    this.room,
    this.loading = true,
    this.error,
    this.busy = false,
    this.left = false,
    this.kicked = false,
    this.hostNotice,
    this.connection = ReverbConnectionState.disconnected,
  });

  final GameRoom? room;
  final bool loading;
  final String? error;

  /// A ready / start / leave call is in flight.
  final bool busy;
  final bool left;

  /// The host removed me from this lobby.
  final bool kicked;

  /// One-shot message after the host role moved (cleared once shown).
  final String? hostNotice;
  final ReverbConnectionState connection;

  RoomViewState copyWith({
    GameRoom? room,
    bool? loading,
    String? error,
    bool clearError = false,
    bool? busy,
    bool? left,
    bool? kicked,
    String? hostNotice,
    bool clearHostNotice = false,
    ReverbConnectionState? connection,
  }) => RoomViewState(
    room: room ?? this.room,
    loading: loading ?? this.loading,
    error: clearError ? null : (error ?? this.error),
    busy: busy ?? this.busy,
    left: left ?? this.left,
    kicked: kicked ?? this.kicked,
    hostNotice: clearHostNotice ? null : (hostNotice ?? this.hostNotice),
    connection: connection ?? this.connection,
  );
}

class RoomController extends AutoDisposeFamilyNotifier<RoomViewState, String> {
  late MultiplayerRepository _repo;
  late ReverbClient _client;
  StreamSubscription<ReverbEvent>? _eventSub;
  StreamSubscription<ReverbConnectionState>? _stateSub;
  String? _channel;
  bool _dropped = false;
  bool _disposed = false;

  String get _code => arg;

  @override
  RoomViewState build(String code) {
    _repo = ref.watch(multiplayerRepositoryProvider);
    _client = ref.watch(reverbClientProvider);
    ref.onDispose(() {
      _disposed = true;
      _detach();
    });
    Future.microtask(_load);
    return RoomViewState(connection: _client.state);
  }

  Future<void> _load() async {
    try {
      var room = await _repo.getRoom(_code);
      if (room.me == null) room = await _repo.joinRoom(_code);
      if (_disposed) return;
      state = state.copyWith(room: room, loading: false, clearError: true);
      await _attach(room.wsChannel);
    } catch (e) {
      if (_disposed) return;
      state = state.copyWith(loading: false, error: apiErrorMessage(e));
    }
  }

  Future<void> retry() async {
    state = state.copyWith(loading: true, clearError: true);
    await _load();
  }

  Future<void> _attach(String channel) async {
    _channel = channel;
    _eventSub = _client.events.listen(_onEvent);
    _stateSub = _client.states.listen(_onConnection);
    await _client.subscribePrivate(channel);
  }

  void _detach() {
    _eventSub?.cancel();
    _stateSub?.cancel();
    _eventSub = null;
    _stateSub = null;
    final c = _channel;
    _channel = null;
    if (c != null) _client.unsubscribe(c);
  }

  void _onConnection(ReverbConnectionState s) {
    if (_disposed) return;
    state = state.copyWith(connection: s);
    if (s == ReverbConnectionState.reconnecting) _dropped = true;
    if (s == ReverbConnectionState.connected && _dropped) {
      _dropped = false;
      unawaited(_resync());
    }
  }

  /// Catches up on anything missed while the socket was down.
  Future<void> _resync() async {
    try {
      final fresh = await _repo.getRoom(_code);
      if (!_disposed) _apply(fresh);
    } catch (e) {
      debugPrint('Room resync failed: $e');
    }
  }

  void _onEvent(ReverbEvent e) {
    if (e.channel != _channel) return;
    final name = e.event.startsWith('.') ? e.event.substring(1) : e.event;
    if (name == 'room.player_kicked') {
      _onKicked(e.data);
      return;
    }
    if (name != 'room.updated' && name != 'room.state_changed') return;
    final current = state.room;
    if (current == null) return;
    final inner = e.data['room'];
    final payload = inner is Map ? Map<String, dynamic>.from(inner) : e.data;
    if (payload['players'] is List) {
      _apply(GameRoom.fromJson(payload));
    } else if (payload['status'] is String) {
      state = state.copyWith(
        room: current.withStatus(payload['status'] as String),
      );
    } else {
      unawaited(_resync());
    }
  }

  void _onKicked(Map<String, dynamic> data) {
    final inner = data['data'];
    final raw =
        data['kicked_progression_id'] ??
        (inner is Map ? inner['kicked_progression_id'] : null);
    final kickedId = raw is num ? raw.toInt() : int.tryParse('$raw') ?? 0;
    final myId = state.room?.myProgressionId ?? 0;
    if (kickedId != 0 && kickedId == myId) {
      _detach();
      state = state.copyWith(kicked: true, left: true);
    } else {
      unawaited(_resync());
    }
  }

  void _apply(GameRoom incoming) {
    final current = state.room;
    final next = current == null ? incoming : current.adoptBroadcast(incoming);
    // A direct response carries my id; keep it when a broadcast lacks one.
    final prevHost = current?.hostProgressionId ?? 0;
    String? notice;
    if (next.status == RoomStatus.waiting &&
        prevHost != 0 &&
        next.hostProgressionId != 0 &&
        next.hostProgressionId != prevHost) {
      if (next.hostProgressionId == next.myProgressionId) {
        notice = 'You are now the room host!';
      } else {
        final host = next.players
            .where((p) => p.progressionId == next.hostProgressionId)
            .firstOrNull;
        notice = '${host?.displayName ?? 'Someone'} is now the host';
      }
    }
    state = state.copyWith(room: next, loading: false, hostNotice: notice);
  }

  void clearHostNotice() => state = state.copyWith(clearHostNotice: true);

  Future<void> kickPlayer(int progressionId) async {
    final room = state.room;
    if (room == null || state.busy || !room.iAmHost) return;
    await _run(
      () async =>
          _apply(await _repo.kickPlayer(_code, progressionId: progressionId)),
    );
  }

  Future<void> toggleReady() async {
    final room = state.room;
    final me = room?.me;
    if (room == null || me == null || state.busy) return;
    await _run(() async => _apply(await _repo.setReady(_code, !me.isReady)));
  }

  Future<void> startMatch() async {
    final room = state.room;
    if (room == null || state.busy || !room.canStart) return;
    await _run(() async => _apply(await _repo.startRoom(_code)));
  }

  Future<void> leaveRoom() async {
    if (state.left) return;
    _detach();
    state = state.copyWith(left: true);
    try {
      await _repo.leaveRoom(_code);
    } catch (e) {
      debugPrint('Leave room failed: $e');
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      await action();
      if (!_disposed) state = state.copyWith(busy: false);
    } catch (e) {
      if (!_disposed) {
        state = state.copyWith(busy: false, error: apiErrorMessage(e));
      }
    }
  }
}

final roomControllerProvider = NotifierProvider.autoDispose
    .family<RoomController, RoomViewState, String>(RoomController.new);
