import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../config/app_config.dart';
import 'token_provider.dart';

/// App-wide WebSocket client for live chat messages and realtime events.
///
/// Connects to `wss://<api-host>/ws/v1/events/`, authenticates within 10s
/// using `{"type": "auth", "token": "..."}`, and broadcasts parsed events.
class RealtimeEventsService {
  RealtimeEventsService({
    required this._config,
    required this._tokenProvider,
  });

  final AppConfig _config;
  final TokenProvider _tokenProvider;

  final _eventsController = StreamController<Map<String, dynamic>>.broadcast();

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  Timer? _reconnectTimer;

  bool _connecting = false;
  bool _connected = false;
  bool _ready = false;
  bool _manuallyClosed = false;
  int _reconnectAttempt = 0;

  Stream<Map<String, dynamic>> get events => _eventsController.stream;
  bool get isReady => _ready;

  Uri _buildWebSocketUri() {
    final base = Uri.parse(_config.apiBaseUrl);
    final scheme = base.scheme == 'https' ? 'wss' : 'ws';
    return Uri(
      scheme: scheme,
      host: base.host,
      port: base.hasPort ? base.port : null,
      path: '/ws/v1/events/',
    );
  }

  Future<void> connect({bool forceRefreshToken = false}) async {
    if (_config.useMockData) return;
    if (_connected || _connecting) return;

    _manuallyClosed = false;
    _connecting = true;

    try {
      final token = await _tokenProvider.getIdToken(
        forceRefresh: forceRefreshToken,
      );
      if (token == null || token.isEmpty) {
        _connecting = false;
        return;
      }

      final uri = _buildWebSocketUri();
      if (kDebugMode) {
        debugPrint('[ws] Connecting to $uri');
      }

      final channel = WebSocketChannel.connect(uri);
      _channel = channel;

      _subscription = channel.stream.listen(
        (raw) {
          if (raw is! String) return;
          try {
            final decoded = jsonDecode(raw);
            if (decoded is Map<String, dynamic>) {
              final type = decoded['type']?.toString();
              if (type == 'ready') {
                _ready = true;
                _reconnectAttempt = 0;
                if (kDebugMode) debugPrint('[ws] Ready');
              }
              _eventsController.add(decoded);
            }
          } catch (e) {
            if (kDebugMode) debugPrint('[ws] Parse error: $e');
          }
        },
        onError: (Object error) {
          if (kDebugMode) debugPrint('[ws] Error: $error');
          _handleDisconnect();
        },
        onDone: () {
          if (kDebugMode) debugPrint('[ws] Closed');
          _handleDisconnect();
        },
      );

      _connected = true;
      _connecting = false;
      channel.sink.add(jsonEncode({'type': 'auth', 'token': token}));
    } catch (e) {
      if (kDebugMode) debugPrint('[ws] Connect failed: $e');
      _connecting = false;
      _handleDisconnect();
    }
  }

  void _handleDisconnect() {
    final closeCode = _channel?.closeCode;
    _connected = false;
    _connecting = false;
    _ready = false;
    _subscription?.cancel();
    _subscription = null;
    _channel = null;

    if (closeCode == 4403) {
      _manuallyClosed = true;
      _eventsController.add({'type': 'auth.revoked'});
      return;
    }

    if (!_manuallyClosed && !_config.useMockData) {
      _scheduleReconnect(forceRefreshToken: closeCode == 4401);
    }
  }

  void _scheduleReconnect({bool forceRefreshToken = false}) {
    _reconnectTimer?.cancel();
    final seconds = forceRefreshToken ? 1 : (2 << _reconnectAttempt).clamp(2, 15);
    _reconnectAttempt = (_reconnectAttempt + 1).clamp(0, 4);
    _reconnectTimer = Timer(Duration(seconds: seconds), () {
      if (!_manuallyClosed) {
        connect(forceRefreshToken: forceRefreshToken);
      }
    });
  }

  /// Called when the app returns to the foreground.
  Future<void> onAppResumed() async {
    if (_config.useMockData) return;
    if (!_connected && !_connecting) {
      await connect();
    }
    _eventsController.add({'type': 'app.resumed'});
  }

  Future<void> disconnect() async {
    _manuallyClosed = true;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _connected = false;
    _connecting = false;
    _ready = false;
    await _subscription?.cancel();
    _subscription = null;
    await _channel?.sink.close();
    _channel = null;
  }

  void dispose() {
    disconnect();
    _eventsController.close();
  }
}
