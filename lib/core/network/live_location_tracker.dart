import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../../features/nearby/data/datasources/live_remote_datasource.dart';
import '../config/app_config.dart';

/// Sends throttled location updates to `POST /me/location/` while live.
///
/// Uses [locationUpdateSeconds] (default 90s) and [locationUpdateMeters]
/// (default 50m) from `/config/`, and enforces at most 1 update every 30s.
class LiveLocationTracker {
  LiveLocationTracker({
    required AppConfig config,
    required LiveRemoteDataSource liveRemoteDataSource,
  })  : _config = config,
        _liveRemoteDataSource = liveRemoteDataSource;

  final AppConfig _config;
  final LiveRemoteDataSource _liveRemoteDataSource;

  StreamSubscription<Position>? _positionSub;
  Timer? _periodicTimer;
  DateTime? _lastSentAt;
  bool _running = false;

  static const _minInterval = Duration(seconds: 30);

  void start({int updateSeconds = 90, int updateMeters = 50}) {
    if (_config.useMockData || _running) return;
    _running = true;

    final safeSeconds = updateSeconds < 30 ? 30 : updateSeconds;
    final safeMeters = updateMeters < 10 ? 10 : updateMeters;

    _positionSub = Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: safeMeters,
      ),
    ).listen((pos) => _sendIfAllowed(pos.latitude, pos.longitude));

    _periodicTimer = Timer.periodic(
      Duration(seconds: safeSeconds),
      (_) async {
        if (!_running) return;
        final now = DateTime.now();
        if (_lastSentAt != null && now.difference(_lastSentAt!) < _minInterval) {
          return;
        }
        try {
          final pos = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.medium,
            ),
          );
          await _sendIfAllowed(pos.latitude, pos.longitude);
        } catch (_) {}
      },
    );
  }

  Future<void> _sendIfAllowed(double lat, double lng) async {
    if (!_running) return;
    final now = DateTime.now();
    if (_lastSentAt != null && now.difference(_lastSentAt!) < _minInterval) {
      return;
    }
    _lastSentAt = now;
    await _liveRemoteDataSource.updateLocation(
      lat: lat,
      lng: lng,
      recordedAt: now.toUtc().toIso8601String(),
    );
  }

  void stop() {
    _running = false;
    _positionSub?.cancel();
    _positionSub = null;
    _periodicTimer?.cancel();
    _periodicTimer = null;
  }
}
