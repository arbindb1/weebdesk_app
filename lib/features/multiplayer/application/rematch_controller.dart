import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_error.dart';
import '../data/multiplayer_repository.dart';
import '../data/reverb_client.dart';
import '../domain/multiplayer_models.dart';
import 'reverb_providers.dart';
import 'room_controller.dart';

@immutable
class RematchState {
  const RematchState({this.offer, this.busy = false});

  final RematchOffer? offer;
  final bool busy;
}

/// Outcome of a rematch tap: a room to enter, or a message to show.
typedef RematchResult = ({GameRoom? room, String? error});

/// Listens for `room.rematch_offered` on the finished match's channel (the
/// match controller keeps it subscribed) and sends rematch requests.
class RematchController
    extends AutoDisposeFamilyNotifier<RematchState, String> {
  StreamSubscription<ReverbEvent>? _sub;

  @override
  RematchState build(String code) {
    final client = ref.watch(reverbClientProvider);
    _sub = client.events.listen(_onEvent);
    ref.onDispose(() => _sub?.cancel());
    return const RematchState();
  }

  void _onEvent(ReverbEvent e) {
    if (e.channel != 'private-room.$arg') return;
    final name = e.event.startsWith('.') ? e.event.substring(1) : e.event;
    if (name != 'room.rematch_offered') return;
    final offer = RematchOffer.fromJson(e.data);
    final myId = ref.read(roomControllerProvider(arg)).room?.myProgressionId;
    if (myId != null && myId != 0 && offer.offeredByProgressionId == myId) {
      return; // my own offer echoing back
    }
    state = RematchState(offer: offer, busy: state.busy);
  }

  Future<RematchResult> request() async {
    if (state.busy) return (room: null, error: null);
    state = RematchState(offer: state.offer, busy: true);
    try {
      final res = await ref
          .read(multiplayerRepositoryProvider)
          .requestRematch(arg);
      return (room: res.rematchRoom, error: null);
    } catch (e) {
      final status = e is DioException ? e.response?.statusCode : null;
      final msg = status == 409
          ? 'That rematch room is full or closed.'
          : apiErrorMessage(e);
      return (room: null, error: msg);
    } finally {
      state = RematchState(offer: state.offer);
    }
  }
}

final rematchControllerProvider = NotifierProvider.autoDispose
    .family<RematchController, RematchState, String>(RematchController.new);
