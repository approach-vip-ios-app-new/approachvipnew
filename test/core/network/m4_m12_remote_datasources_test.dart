import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:approachable/core/network/api_client.dart';
import 'package:approachable/core/network/app_config_remote_datasource.dart';
import 'package:approachable/features/activities/data/datasources/activities_remote_datasource.dart';
import 'package:approachable/features/chat/data/datasources/chat_remote_datasource.dart';
import 'package:approachable/features/nearby/data/datasources/live_remote_datasource.dart';
import 'package:approachable/features/profile/data/datasources/notifications_remote_datasource.dart';
import 'package:approachable/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:approachable/features/waves/data/datasources/waves_remote_datasource.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  late _MockApiClient api;

  setUp(() {
    api = _MockApiClient();
  });

  test('M4/M5/M11 config, live session, location, and nearby calls', () async {
    when(() => api.get('config/', requiresAuth: true))
        .thenAnswer((_) async => const Right({'dailyWaveLimit': 20}));
    when(
      () => api.post(
        'live/',
        data: {'reason': 'coffee', 'durationMinutes': 60},
        requiresAuth: true,
      ),
    ).thenAnswer((_) async => const Right({'active': true}));
    when(
      () => api.post(
        'me/location/',
        data: {'lat': 34.05, 'lng': -118.24},
        requiresAuth: true,
      ),
    ).thenAnswer((_) async => const Right({'updated': true}));
    when(() => api.get('nearby/?radiusMiles=1.0&reason=coffee', requiresAuth: true))
        .thenAnswer((_) async => const Right({'members': []}));
    when(() => api.delete('live/', requiresAuth: true))
        .thenAnswer((_) async => const Right({'active': false}));

    final configDs = AppConfigRemoteDataSource(api);
    final liveDs = LiveRemoteDataSource(api);
    expect((await configDs.fetchConfig()).isRight(), isTrue);
    expect((await liveDs.goLive(reason: 'coffee', durationMinutes: 60)).isRight(), isTrue);
    expect((await liveDs.updateLocation(lat: 34.05, lng: -118.24)).isRight(), isTrue);
    expect((await liveDs.getNearby(radiusMiles: 1.0, reason: 'coffee')).isRight(), isTrue);
    expect((await liveDs.stopLive()).isRight(), isTrue);
  });

  test('M6/M7 waves, connections, messages, and read receipts', () async {
    when(
      () => api.post(
        'waves/',
        data: {'memberId': 'p1', 'note': 'Hi!'},
        requiresAuth: true,
      ),
    ).thenAnswer((_) async => const Right({'id': 'w1'}));
    when(() => api.post('waves/w1/accept/', requiresAuth: true))
        .thenAnswer((_) async => const Right({'connectionId': 'c1'}));
    when(
      () => api.post(
        'connections/c1/messages/',
        data: {'body': 'Hey'},
        requiresAuth: true,
      ),
    ).thenAnswer((_) async => const Right({'id': 'm1'}));
    when(() => api.post('connections/c1/read/', requiresAuth: true))
        .thenAnswer((_) async => const Right({'read': true}));

    final wavesDs = WavesRemoteDataSource(api);
    final chatDs = ChatRemoteDataSource(api);
    expect((await wavesDs.sendWave(memberId: 'p1', note: 'Hi!')).isRight(), isTrue);
    expect((await wavesDs.acceptWave('w1')).isRight(), isTrue);
    expect((await chatDs.sendMessage(connectionId: 'c1', body: 'Hey')).isRight(), isTrue);
    expect((await chatDs.markRead('c1')).isRight(), isTrue);
  });

  test('M8/M9/M10 notifications, activities, edit profile, block, and report',
      () async {
    when(
      () => api.post(
        'me/devices/',
        data: {'token': 'fcm-1', 'platform': 'android'},
        requiresAuth: true,
      ),
    ).thenAnswer((_) async => const Right({'registered': true}));
    when(() => api.get('activities/?category=coffee', requiresAuth: true))
        .thenAnswer((_) async => const Right({'activities': []}));
    when(
      () => api.patch(
        'me/profile/',
        data: {'bio': 'Updated'},
        requiresAuth: true,
      ),
    ).thenAnswer((_) async => const Right({'bio': 'Updated'}));
    when(
      () => api.post(
        'blocks/',
        data: {'memberId': 'p2'},
        requiresAuth: true,
      ),
    ).thenAnswer((_) async => const Right({'blocked': true}));
    when(
      () => api.post(
        'reports/',
        data: {'memberId': 'p2', 'reason': 'Spam', 'details': ''},
        requiresAuth: true,
      ),
    ).thenAnswer((_) async => const Right({'submitted': true}));

    final notifDs = NotificationsRemoteDataSource(api);
    final actDs = ActivitiesRemoteDataSource(api);
    final profDs = ProfileRemoteDataSource(api);
    expect((await notifDs.registerDevice(token: 'fcm-1', platform: 'android')).isRight(), isTrue);
    expect((await actDs.getActivities(category: 'coffee')).isRight(), isTrue);
    expect((await profDs.editProfile(bio: 'Updated')).isRight(), isTrue);
    expect((await profDs.blockMember('p2')).isRight(), isTrue);
    expect((await profDs.submitReport(memberId: 'p2', reason: 'Spam')).isRight(), isTrue);
  });
}
