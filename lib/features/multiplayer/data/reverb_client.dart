import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../../core/network/dio_client.dart';

enum ReverbConnectionState { disconnected, connecting, connected, reconnecting }

/// One decoded server event. [event] has no leading dot.
@immutable
class ReverbEvent {
  const ReverbEvent({
    required this.channel,
    required this.event,
    required this.data,
  });

  final String? channel;
  final String event;
  final Map<String, dynamic> data;
}

typedef ChannelAuthorizer =
    Future<String> Function(String socketId, String channelName);

typedef SocketConnector = WebSocketChannel Function(Uri uri);

/// Pusher-protocol v7 client for Laravel Reverb.
class ReverbClient {
  ReverbClient({
    required this.authorize,
    SocketConnector? connector,
    Uri? endpoint,
  }) : _connector = connector ?? WebSocketChannel.connect,
       _endpoint = endpoint ?? _defaultEndpoint();

  static const Duration _pingEvery = Duration(seconds: 25);
  static const Duration _maxBackoff = Duration(seconds: 15);

  final ChannelAuthorizer authorize;
  final SocketConnector _connector;
  final Uri _endpoint;

  final _events = StreamController<ReverbEvent>.broadcast();
  final _states = StreamController<ReverbConnectionState>.broadcast();

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _sub;
  Timer? _pingTimer;
  Timer? _reconnectTimer;
  Completer<String>? _socketId;
  final Set<String> _channels = {};
  int _attempt = 0;
  bool _disposed = false;
  bool _wantConnected = false;
  ReverbConnectionState _state = ReverbConnectionState.disconnected;

  Stream<ReverbEvent> get events => _events.stream;
  Stream<ReverbConnectionState> get states => _states.stream;
  ReverbConnectionState get state => _state;

  static Uri _defaultEndpoint() => Uri(
    scheme: reverbScheme,
    host: reverbHost,
    port: reverbPort,
    path: '/app/$reverbAppKey',
    queryParameters: const {
      'protocol': '7',
      'client': 'weebdesk-flutter',
      'version': '1.0',
      'flash': 'false',
    },
  );

  void _setState(ReverbConnectionState s) {
    if (_disposed || _state == s) return;
    _state = s;
    _states.add(s);
  }

  /// Opens the socket. Safe to call repeatedly.
  void connect() {
    if (_disposed) return;
    _wantConnected = true;
    if (_channel != null) return;
    _open(
      _attempt == 0
          ? ReverbConnectionState.connecting
          : ReverbConnectionState.reconnecting,
    );
  }

  void _open(ReverbConnectionState next) {
    _setState(next);
    _socketId = Completer<String>();
    try {
      final ch = _connector(_endpoint);
      _channel = ch;
      _sub = ch.stream.listen(
        _onMessage,
        onError: (Object e) => _onClosed(),
        onDone: _onClosed,
        cancelOnError: true,
      );
    } catch (e) {
      debugPrint('Reverb connect failed: $e');
      _onClosed();
    }
  }

  void _onMessage(dynamic raw) {
    if (raw is! String) return;
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } catch (_) {
      return;
    }
    if (decoded is! Map) return;
    final name = normalizeEventName('${decoded['event'] ?? ''}');
    final data = decodeData(decoded['data']);
    final channel = decoded['channel'] as String?;

    switch (name) {
      case 'pusher:connection_established':
        final id = data['socket_id'];
        if (id is! String) return;
        _attempt = 0;
        _setState(ReverbConnectionState.connected);
        if (!(_socketId?.isCompleted ?? true)) _socketId!.complete(id);
        final timeout = data['activity_timeout'];
        _startPing(
          timeout is num && timeout > 0
              ? Duration(seconds: math.min(timeout.toInt(), 25))
              : _pingEvery,
        );
        for (final c in _channels.toList()) {
          unawaited(_sendSubscribe(c));
        }
      case 'pusher:ping':
        _send({'event': 'pusher:pong', 'data': <String, dynamic>{}});
      case 'pusher:pong' || 'pusher_internal:subscription_succeeded':
        break;
      case 'pusher:error':
        debugPrint('Reverb error: $data');
      default:
        if (!_events.isClosed) {
          _events.add(ReverbEvent(channel: channel, event: name, data: data));
        }
    }
  }

  void _startPing(Duration every) {
    _pingTimer?.cancel();
    _pingTimer = Timer.periodic(
      every,
      (_) => _send({'event': 'pusher:ping', 'data': <String, dynamic>{}}),
    );
  }

  void _send(Map<String, dynamic> message) {
    try {
      _channel?.sink.add(jsonEncode(message));
    } catch (e) {
      debugPrint('Reverb send failed: $e');
    }
  }

  void _onClosed() {
    _pingTimer?.cancel();
    _sub?.cancel();
    _sub = null;
    _channel = null;
    if (_disposed || !_wantConnected) {
      _setState(ReverbConnectionState.disconnected);
      return;
    }
    _setState(ReverbConnectionState.reconnecting);
    final secs = math.min(1 << math.min(_attempt, 4), _maxBackoff.inSeconds);
    _attempt++;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(Duration(seconds: secs), () {
      if (_disposed || !_wantConnected) return;
      _open(ReverbConnectionState.reconnecting);
    });
  }

  /// Subscribes to a private channel; it is re-subscribed after reconnects.
  Future<void> subscribePrivate(String channelName) async {
    _channels.add(channelName);
    connect();
    if (_state == ReverbConnectionState.connected) {
      await _sendSubscribe(channelName);
    }
    // Otherwise the connection_established handler subscribes it.
  }

  Future<void> _sendSubscribe(String channelName) async {
    try {
      final id = await _socketId!.future;
      final auth = await authorize(id, channelName);
      if (_disposed || !_channels.contains(channelName)) return;
      _send({
        'event': 'pusher:subscribe',
        'data': {'auth': auth, 'channel': channelName},
      });
    } catch (e) {
      debugPrint('Reverb subscribe $channelName failed: $e');
    }
  }

  void unsubscribe(String channelName) {
    if (!_channels.remove(channelName)) return;
    _send({
      'event': 'pusher:unsubscribe',
      'data': {'channel': channelName},
    });
  }

  Future<void> disconnect() async {
    _wantConnected = false;
    _reconnectTimer?.cancel();
    _pingTimer?.cancel();
    await _sub?.cancel();
    _sub = null;
    final ch = _channel;
    _channel = null;
    try {
      await ch?.sink.close();
    } catch (_) {}
    _setState(ReverbConnectionState.disconnected);
  }

  Future<void> dispose() async {
    if (_disposed) return;
    await disconnect();
    _disposed = true;
    _channels.clear();
    await _events.close();
    await _states.close();
  }

  /// `.room.updated` -> `room.updated`.
  @visibleForTesting
  static String normalizeEventName(String name) =>
      name.startsWith('.') ? name.substring(1) : name;

  /// Reverb sends `data` as a JSON string or an already-decoded map.
  @visibleForTesting
  static Map<String, dynamic> decodeData(Object? data) {
    try {
      final v = data is String && data.isNotEmpty ? jsonDecode(data) : data;
      if (v is Map) return Map<String, dynamic>.from(v);
    } catch (_) {}
    return <String, dynamic>{};
  }
}
