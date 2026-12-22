import 'package:dartz/dartz.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/distance_bands.dart';
import '../../../activities/data/datasources/activities_remote_datasource.dart';
import '../../../waves/data/datasources/waves_remote_datasource.dart';
import '../../domain/entities/nearby_member.dart';
import '../../domain/repositories/nearby_repository.dart';
import '../datasources/live_remote_datasource.dart';
import '../datasources/nearby_mock_datasource.dart';

class NearbyRepositoryImpl implements NearbyRepository {
  const NearbyRepositoryImpl(
    this._dataSource, {
    this._liveRemoteDataSource,
    this._wavesRemoteDataSource,
    this._activitiesRemoteDataSource,
    this._useMockData = true,
  });

  final NearbyMockDataSource _dataSource;
  final LiveRemoteDataSource? _liveRemoteDataSource;
  final WavesRemoteDataSource? _wavesRemoteDataSource;
  final ActivitiesRemoteDataSource? _activitiesRemoteDataSource;
  final bool _useMockData;

  DistanceBand _bandFor(double? miles) {
    if (miles == null || miles <= 0.1) return DistanceBand.underPointOne;
    if (miles <= 0.2) return DistanceBand.pointTwo;
    if (miles <= 0.5) return DistanceBand.pointFive;
    if (miles <= 1.0) return DistanceBand.oneMile;
    return DistanceBand.overOneMile;
  }

  String _initialsFor(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'AP';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  int _parseAge(Map<String, dynamic> json) {
    final rawAge = json['age'];
    if (rawAge is num && rawAge > 0) return rawAge.toInt();
    if (rawAge is String) {
      final parsed = int.tryParse(rawAge.trim());
      if (parsed != null && parsed > 0) return parsed;
    }
    final dobRaw = (json['dateOfBirth'] ?? json['date_of_birth'] ?? json['dob'])
        ?.toString();
    final dob = dobRaw != null ? DateTime.tryParse(dobRaw) : null;
    if (dob != null) {
      final now = DateTime.now();
      var age = now.year - dob.year;
      if (now.month < dob.month ||
          (now.month == dob.month && now.day < dob.day)) {
        age--;
      }
      if (age > 0) return age;
    }
    return 0;
  }

  NearbyMember _mapMember(Map<String, dynamic> json, [int index = 0]) {
    final name = (json['name'] as String?) ?? 'Member';
    final miles = (json['distanceMiles'] as num?)?.toDouble();
    final reason = json['reason'] as String?;
    final rawVibes = json['vibes'];
    final vibes = rawVibes is List
        ? rawVibes.map((e) => e.toString()).toList()
        : const <String>[];
    final walking = miles == null ? 3 : (miles * 20).round().clamp(1, 45);
    return NearbyMember(
      id: (json['publicId'] ?? json['id'] ?? '').toString(),
      name: name,
      age: _parseAge(json),
      initials: _initialsFor(name),
      vibes: vibes,
      hereFor: reason != null && reason.isNotEmpty ? [reason] : const [],
      bio: (json['bio'] as String?) ?? '',
      distanceBand: _bandFor(miles),
      gradientIndex: index % 6,
      isOnline: true,
      walkingMinutes: walking,
    );
  }

  @override
  Future<Either<Failure, HomeDiscoveryData>> getHomeDiscovery() async {
    final data = await _dataSource.getHomeDiscovery();
    if (!_useMockData && _activitiesRemoteDataSource != null) {
      final res = await _activitiesRemoteDataSource.getActivities();
      final liveActivities = res.fold(
        (_) => const <HomeActivityPreview>[],
        (json) {
          final raw = json['activities'] ?? json['results'];
          if (raw is! List) return const <HomeActivityPreview>[];
          return [
            for (final item in raw)
              if (item is Map<String, dynamic>)
                () {
                  final dt = (DateTime.tryParse(
                            (item['startsAt'] ?? '').toString(),
                          ) ??
                          DateTime.now())
                      .toLocal();
                  final endDt = DateTime.tryParse(
                    (item['endsAt'] ?? '').toString(),
                  )?.toLocal();
                  const weekdays = [
                    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun',
                  ];
                  const months = [
                    'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
                    'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
                  ];
                  const monthsTitle = [
                    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
                  ];
                  final wd = weekdays[(dt.weekday - 1).clamp(0, 6)];
                  final mo = monthsTitle[(dt.month - 1).clamp(0, 11)];
                  final h12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
                  final mm = dt.minute.toString().padLeft(2, '0');
                  final ampm = dt.hour >= 12 ? 'PM' : 'AM';
                  var dateTimeLabel = '$wd, $mo ${dt.day} · $h12:$mm $ampm';
                  if (endDt != null) {
                    final eh12 = endDt.hour % 12 == 0 ? 12 : endDt.hour % 12;
                    final emm = endDt.minute.toString().padLeft(2, '0');
                    final eampm = endDt.hour >= 12 ? 'PM' : 'AM';
                    dateTimeLabel = '$dateTimeLabel – $eh12:$emm $eampm';
                  }
                  final cat = item['category'];
                  return HomeActivityPreview(
                    id: (item['id'] ?? '').toString(),
                    title: (item['title'] ?? 'Activity').toString(),
                    city: (item['city'] ?? item['venueName'] ?? '').toString(),
                    area: (item['venueName'] ?? item['address'] ?? '').toString(),
                    dayNumber: dt.day.toString().padLeft(2, '0'),
                    monthShort: months[(dt.month - 1).clamp(0, 11)],
                    dateTimeLabel: dateTimeLabel,
                    category: cat is Map<String, dynamic>
                        ? (cat['name']?.toString() ?? 'Social')
                        : (cat?.toString() ?? 'Social'),
                  );
                }(),
          ];
        },
      );
      final counts = <String, int>{};
      for (final activity in liveActivities) {
        counts[activity.category] = (counts[activity.category] ?? 0) + 1;
      }
      final catRes = await _activitiesRemoteDataSource.getCategories();
      final parsedCategories = catRes.fold(
        (_) => const <HomeCategoryItem>[],
        (json) {
          final raw = json['categories'] ??
              json['activityCategories'] ??
              json['results'] ??
              json['items'] ??
              json['data'];
          if (raw is! List) return const <HomeCategoryItem>[];
          return [
            for (final item in raw)
              if (item is Map<String, dynamic>)
                HomeCategoryItem(
                  name: (item['name'] ?? '').toString(),
                  count: counts[(item['name'] ?? '').toString()] ?? 0,
                ),
          ];
        },
      );
      final liveCategories = parsedCategories.isNotEmpty
          ? parsedCategories
          : [
              for (final c in data.categories)
                HomeCategoryItem(
                  name: c.name,
                  count: counts[c.name] ?? 0,
                ),
            ];
      return Right(
        HomeDiscoveryData(
          cities: data.cities,
          categories: liveCategories,
          activities: liveActivities,
          pendingRequestCount: 0,
        ),
      );
    }
    return Right(data);
  }

  @override
  Future<Either<Failure, List<NearbyMember>>> getNearbyMembers({
    double? radiusMiles,
    String? reason,
  }) async {
    if (!_useMockData && _liveRemoteDataSource != null) {
      var res = await _liveRemoteDataSource.getNearby(
        radiusMiles: radiusMiles,
        reason: reason,
      );
      final noLocation = res.fold(
        (f) => f is ValidationFailure && f.reason == 'no-location',
        (_) => false,
      );
      if (noLocation) {
        try {
          final pos = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.medium,
              timeLimit: Duration(seconds: 5),
            ),
          );
          await _liveRemoteDataSource.updateLocation(
            lat: pos.latitude,
            lng: pos.longitude,
            recordedAt: DateTime.now().toUtc().toIso8601String(),
          );
          res = await _liveRemoteDataSource.getNearby(
            radiusMiles: radiusMiles,
            reason: reason,
          );
        } catch (_) {}
      }
      return res.map((json) {
        final raw = json['members'];
        if (raw is! List) return const <NearbyMember>[];
        return [
          for (var i = 0; i < raw.length; i++)
            if (raw[i] is Map<String, dynamic>)
              _mapMember(raw[i] as Map<String, dynamic>, i),
        ];
      });
    }
    final members = await _dataSource.getNearbyMembers();
    return Right(members);
  }

  @override
  Future<Either<Failure, NearbyMember>> getMemberById(String id) async {
    if (!_useMockData && _liveRemoteDataSource != null) {
      final res = await _liveRemoteDataSource.getMemberProfile(id);
      return res.map(_mapMember);
    }
    final member = await _dataSource.getMemberById(id);
    return Right(member);
  }

  @override
  Future<Either<Failure, NearbyMember>> sendApproach({
    required String memberId,
    required String note,
  }) async {
    if (!_useMockData && _wavesRemoteDataSource != null) {
      final res = await _wavesRemoteDataSource.sendWave(
        memberId: memberId,
        note: note,
      );
      return res.fold(
        Left.new,
        (_) async {
          final profile = await getMemberById(memberId);
          return profile.fold(
            (_) => Right(
              NearbyMember(
                id: memberId,
                name: 'Member',
                age: 18,
                initials: 'AP',
                vibes: const [],
                hereFor: const [],
                bio: '',
                distanceBand: DistanceBand.underPointOne,
                approachStatus: ApproachStatus.pending,
              ),
            ),
            (m) => Right(m.copyWith(approachStatus: ApproachStatus.pending)),
          );
        },
      );
    }
    final updated = await _dataSource.sendApproach(
      memberId: memberId,
      note: note,
    );
    return Right(updated);
  }
}
