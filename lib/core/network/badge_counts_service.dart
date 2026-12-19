import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../features/chat/data/datasources/chat_remote_datasource.dart';
import '../../features/waves/data/datasources/waves_remote_datasource.dart';
import '../config/app_config.dart';
import 'realtime_events_service.dart';

/// Holds live badge counts for unread chats and pending incoming waves,
/// synced via REST endpoints and [RealtimeEventsService] WebSocket events.
class BadgeCountsService extends ChangeNotifier {
  BadgeCountsService({
    required AppConfig config,
    required ChatRemoteDataSource chatRemoteDataSource,
    required WavesRemoteDataSource wavesRemoteDataSource,
    required RealtimeEventsService realtimeEventsService,
  })  : _config = config,
        _chatRemoteDataSource = chatRemoteDataSource,
        _wavesRemoteDataSource = wavesRemoteDataSource {
    _wsSub = realtimeEventsService.events.listen(_onRealtimeEvent);
  }

  final AppConfig _config;
  final ChatRemoteDataSource _chatRemoteDataSource;
  final WavesRemoteDataSource _wavesRemoteDataSource;
  StreamSubscription<Map<String, dynamic>>? _wsSub;

  int _totalUnreadChats = 0;
  int _pendingWavesCount = 0;

  int get totalUnreadChats => _totalUnreadChats;
  int get pendingWavesCount => _pendingWavesCount;

  Future<void> refreshAll() async {
    if (_config.useMockData) return;
    await Future.wait([refreshChatsCount(), refreshWavesCount()]);
  }

  Future<void> refreshChatsCount() async {
    if (_config.useMockData) return;
    final res = await _chatRemoteDataSource.getConnections();
    res.fold((_) {}, (json) {
      final rawTotal = json['totalUnreadChats'] ?? json['total_unread_chats'];
      int nextTotal;
      if (rawTotal is int) {
        nextTotal = rawTotal;
      } else if (rawTotal != null && int.tryParse(rawTotal.toString()) != null) {
        nextTotal = int.parse(rawTotal.toString());
      } else {
        final raw = json['connections'] ?? json['results'];
        nextTotal = 0;
        if (raw is List) {
          for (final item in raw) {
            if (item is Map<String, dynamic>) {
              final u = item['unreadCount'] ?? item['unread_count'];
              final count = u is int ? u : int.tryParse(u?.toString() ?? '') ?? 0;
              if (count > 0) nextTotal++;
            }
          }
        }
      }
      if (nextTotal != _totalUnreadChats) {
        _totalUnreadChats = nextTotal;
        notifyListeners();
      }
    });
  }

  Future<void> refreshWavesCount() async {
    if (_config.useMockData) return;
    final res = await _wavesRemoteDataSource.getReceivedWaves();
    res.fold((_) {}, (json) {
      final rawPending = json['pendingCount'] ?? json['pending_count'];
      int nextPending;
      if (rawPending is int) {
        nextPending = rawPending;
      } else if (rawPending != null &&
          int.tryParse(rawPending.toString()) != null) {
        nextPending = int.parse(rawPending.toString());
      } else {
        final raw = json['waves'];
        nextPending = raw is List ? raw.length : 0;
      }
      if (nextPending != _pendingWavesCount) {
        _pendingWavesCount = nextPending;
        notifyListeners();
      }
    });
  }

  void decrementPendingWaves() {
    if (_pendingWavesCount <= 0) return;
    _pendingWavesCount--;
    notifyListeners();
  }

  void decrementUnreadChats() {
    if (_totalUnreadChats <= 0) return;
    _totalUnreadChats--;
    notifyListeners();
  }

  void clear() {
    _totalUnreadChats = 0;
    _pendingWavesCount = 0;
    notifyListeners();
  }

  void _onRealtimeEvent(Map<String, dynamic> event) {
    final type = event['type']?.toString();
    switch (type) {
      case 'ready':
      case 'app.resumed':
        refreshAll();
      case 'wave.received':
      case 'wave.declined':
        refreshWavesCount();
      case 'wave.accepted':
      case 'message.read':
        refreshChatsCount();
      case 'message.new':
        final msg = event['message'];
        final fromMe = msg is Map<String, dynamic> && msg['fromMe'] == true;
        if (!fromMe) {
          refreshChatsCount();
        }
    }
  }

  @override
  void dispose() {
    _wsSub?.cancel();
    super.dispose();
  }
}
