import 'package:dartz/dartz.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/activity_item.dart';
import '../../domain/repositories/activities_repository.dart';
import '../datasources/activities_mock_datasource.dart';
import '../datasources/activities_remote_datasource.dart';

class ActivitiesRepositoryImpl implements ActivitiesRepository {
  const ActivitiesRepositoryImpl(
    this._dataSource, {
    this._remoteDataSource,
    this._useMockData = true,
  });

  final ActivitiesMockDataSource _dataSource;
  final ActivitiesRemoteDataSource? _remoteDataSource;
  final bool _useMockData;

  String _formatTimeOnly(DateTime local) {
    final hour12 =
        local.hour == 0 ? 12 : (local.hour > 12 ? local.hour - 12 : local.hour);
    final amPm = local.hour >= 12 ? 'PM' : 'AM';
    final min = local.minute.toString().padLeft(2, '0');
    return '$hour12:$min $amPm';
  }

  String _formatDateRange(DateTime start, [DateTime? end]) {
    final s = start.toLocal();
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final startStr =
        '${weekdays[s.weekday - 1]}, ${months[s.month - 1]} ${s.day} · ${_formatTimeOnly(s)}';
    if (end == null) return startStr;
    final e = end.toLocal();
    final sameDay = s.year == e.year && s.month == e.month && s.day == e.day;
    if (sameDay) {
      return '$startStr – ${_formatTimeOnly(e)}';
    }
    final endStr =
        '${weekdays[e.weekday - 1]}, ${months[e.month - 1]} ${e.day} · ${_formatTimeOnly(e)}';
    return '$startStr – $endStr';
  }

  ActivityItem _mapActivity(Map<String, dynamic> json) {
    final startsRaw = json['startsAt']?.toString();
    final parsedStarts = startsRaw != null ? DateTime.tryParse(startsRaw) : null;
    final endsRaw = json['endsAt']?.toString();
    final parsedEnds = endsRaw != null ? DateTime.tryParse(endsRaw) : null;
    final startsAt = parsedStarts ?? DateTime.now();
    final startsLabel = parsedStarts != null
        ? _formatDateRange(parsedStarts, parsedEnds)
        : (startsRaw ?? '');
    final catRaw = json['category'];
    final category = catRaw is Map<String, dynamic>
        ? (catRaw['name']?.toString() ?? 'Social')
        : (catRaw?.toString() ?? 'Social');
    final host = json['host'] as Map<String, dynamic>? ??
        json['organiser'] as Map<String, dynamic>? ??
        const {};
    final hostType = (host['type'] ?? 'organiser').toString().trim();
    final hostId =
        (host['publicId'] ?? host['id'] ?? 'admin').toString().trim();
    final hostPhotoUrl = host['photoUrl']?.toString();
    final orgNameRaw =
        (host['name'] ?? json['organiserName'] ?? 'Approach')
            .toString()
            .trim();
    final orgName = orgNameRaw.isEmpty
        ? 'Approach'
        : '${orgNameRaw[0].toUpperCase()}${orgNameRaw.substring(1)}';
    final initials = orgName.isEmpty
        ? 'AP'
        : orgName.substring(0, orgName.length >= 2 ? 2 : 1).toUpperCase();
    final contactParts = [
      if (host['phone'] != null && host['phone'].toString().trim().isNotEmpty)
        host['phone'].toString().trim(),
      if (host['email'] != null && host['email'].toString().trim().isNotEmpty)
        host['email'].toString().trim(),
      if (host['website'] != null &&
          host['website'].toString().trim().isNotEmpty)
        host['website'].toString().trim(),
    ];
    final venue = (json['venueName'] ?? '').toString().trim();
    final city = (json['city'] ?? '').toString().trim();
    final address = (json['address'] ?? '').toString().trim();
    final rawMapsUrl =
        (json['mapsUrl'] ?? json['maps_url'] ?? '').toString().trim();
    final lat = json['lat'];
    final lng = json['lng'];
    final fallbackQuery = (lat != null && lng != null)
        ? '$lat,$lng'
        : [venue, address, city].where((s) => s.isNotEmpty).join(', ');
    final resolvedMapsUrl = rawMapsUrl.isNotEmpty
        ? rawMapsUrl
        : (fallbackQuery.isNotEmpty
            ? 'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(fallbackQuery)}'
            : '');

    return ActivityItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Activity').toString(),
      category: category,
      city: city.isNotEmpty ? city : (venue.isNotEmpty ? venue : address),
      area: venue.isNotEmpty ? venue : address,
      startsAt: startsAt,
      startsAtLabel: startsLabel,
      hostId: hostId.isNotEmpty ? hostId : 'admin',
      hostName: orgName,
      hostInitials: initials,
      hostType: hostType.isNotEmpty ? hostType : 'organiser',
      hostPhotoUrl:
          hostPhotoUrl != null && hostPhotoUrl.isNotEmpty ? hostPhotoUrl : null,
      description: (json['description'] ?? '').toString(),
      secretAddress: address,
      hostNotes: contactParts.join('\n'),
      mapsUrl: resolvedMapsUrl,
      isPast: json['isPast'] as bool? ?? false,
      isMine: json['isMine'] as bool? ?? false,
      requiresApproval: false,
      isCancelled: json['status'] == 'cancelled',
    );
  }

  Future<Either<Failure, List<ActivityItem>>> _fetchPagedActivities({
    String? when,
  }) async {
    final remote = _remoteDataSource!;
    final items = <ActivityItem>[];
    var offset = 0;
    var hasMore = true;

    while (hasMore) {
      final res = await remote.getActivities(
        when: when,
        limit: 100,
        offset: offset,
      );
      if (res.isLeft()) {
        if (offset == 0) {
          return res.map((_) => const <ActivityItem>[]);
        }
        break;
      }
      final json = res.getOrElse(() => const {});
      final raw = json['activities'] ?? json['results'];
      final pageCount = raw is List ? raw.length : 0;
      if (raw is List) {
        for (final item in raw) {
          if (item is Map<String, dynamic>) {
            items.add(_mapActivity(item));
          }
        }
      }
      hasMore = json['hasMore'] == true && pageCount > 0;
      offset += pageCount;
    }

    return Right(items);
  }

  @override
  Future<Either<Failure, ActivitiesBundle>> getActivities() async {
    if (!_useMockData && _remoteDataSource != null) {
      final upcomingRes = await _fetchPagedActivities();
      if (upcomingRes.isLeft()) {
        return upcomingRes.map(
          (_) => (
            activities: const <ActivityItem>[],
            partnerSpots: const <PartnerSpot>[],
            popularCafes: const <PopularCafe>[],
          ),
        );
      }
      final upcoming = upcomingRes.getOrElse(() => const <ActivityItem>[]);
      final pastRes = await _fetchPagedActivities(when: 'past');
      final past = pastRes.fold(
        (_) => const <ActivityItem>[],
        (items) => items.map((a) => a.copyWith(isPast: true)).toList(),
      );
      return Right((
        activities: [...upcoming, ...past],
        partnerSpots: const <PartnerSpot>[],
        popularCafes: const <PopularCafe>[],
      ));
    }
    try {
      return Right(await _dataSource.getActivities());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ActivityItem>> getActivityDetail(String id) async {
    if (!_useMockData && _remoteDataSource != null) {
      final res = await _remoteDataSource.getActivityDetail(id);
      return res.map(_mapActivity);
    }
    try {
      return Right(await _dataSource.getActivityDetail(id));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ActivityItem>> toggleRsvp({
    required String activityId,
    required bool cancel,
  }) async {
    if (!_useMockData) {
      return const Left(
        ValidationFailure('RSVP is not available yet.'),
      );
    }
    try {
      return Right(
        await _dataSource.toggleRsvp(activityId: activityId, cancel: cancel),
      );
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ActivityItem>> hostActivity({
    String? existingId,
    required String title,
    required String category,
    required String city,
    required String area,
    required DateTime startsAt,
    required String description,
    required int capacity,
    required bool requiresApproval,
    required String secretAddress,
    required String hostNotes,
    double? lat,
    double? lng,
    DateTime? endsAt,
    String? priceAmount,
    String? priceCurrency,
    String? priceNote,
    String? imagePath,
    int? categoryId,
  }) async {
    if (!_useMockData && _remoteDataSource != null) {
      dynamic resolvedCategoryId = categoryId;
      if (resolvedCategoryId == null) {
        final catsRes = await _remoteDataSource.getCategories();
        catsRes.fold((_) {}, (json) {
          final raw = json['categories'] ?? json['results'];
          if (raw is List) {
            for (final c in raw) {
              if (c is Map<String, dynamic>) {
                final name = (c['name'] ?? '').toString().trim().toLowerCase();
                if (name == category.trim().toLowerCase()) {
                  resolvedCategoryId = c['id'];
                  break;
                }
                resolvedCategoryId ??= c['id'];
              }
            }
          }
        });
      }

      var resolvedLat = lat ?? 0.0;
      var resolvedLng = lng ?? 0.0;
      if (lat == null || lng == null) {
        try {
          final perm = await Geolocator.checkPermission();
          if (perm == LocationPermission.whileInUse ||
              perm == LocationPermission.always) {
            final pos = await Geolocator.getLastKnownPosition() ??
                await Geolocator.getCurrentPosition(
                  locationSettings: const LocationSettings(
                    accuracy: LocationAccuracy.medium,
                    timeLimit: Duration(seconds: 4),
                  ),
                );
            resolvedLat = lat ?? pos.latitude;
            resolvedLng = lng ?? pos.longitude;
          }
        } catch (_) {}
      }

      final payload = <String, dynamic>{
        'title': title.trim(),
        if (resolvedCategoryId != null) 'categoryId': resolvedCategoryId,
        'startsAt': startsAt.toUtc().toIso8601String(),
        if (endsAt != null) 'endsAt': endsAt.toUtc().toIso8601String(),
        'venueName': area.trim().isNotEmpty ? area.trim() : city.trim(),
        if (secretAddress.trim().isNotEmpty) 'address': secretAddress.trim(),
        'lat': resolvedLat,
        'lng': resolvedLng,
        if (priceAmount != null && priceAmount.trim().isNotEmpty)
          'priceAmount': priceAmount.trim(),
        if (priceCurrency != null && priceCurrency.trim().isNotEmpty)
          'priceCurrency': priceCurrency.trim().toUpperCase(),
        if (priceNote != null && priceNote.trim().isNotEmpty)
          'priceNote': priceNote.trim(),
        if (description.trim().isNotEmpty) 'description': description.trim(),
      };

      final res = existingId != null
          ? await _remoteDataSource.updateActivity(existingId, payload)
          : await _remoteDataSource.createActivity(
              payload,
              imagePath: imagePath,
            );
      return res.map(_mapActivity);
    }
    try {
      return Right(
        await _dataSource.hostActivity(
          existingId: existingId,
          title: title,
          category: category,
          city: city,
          area: area,
          startsAt: startsAt,
          description: description,
          capacity: capacity,
          requiresApproval: requiresApproval,
          secretAddress: secretAddress,
          hostNotes: hostNotes,
        ),
      );
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ActivityItem>> cancelActivity(String activityId) async {
    if (!_useMockData && _remoteDataSource != null) {
      final res = await _remoteDataSource.cancelActivity(activityId);
      return res.map(_mapActivity);
    }
    try {
      return Right(await _dataSource.cancelActivity(activityId));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ActivityItem>> respondToGuest({
    required String activityId,
    required String guestId,
    required bool approve,
  }) async {
    try {
      return Right(
        await _dataSource.respondToGuest(
          activityId: activityId,
          guestId: guestId,
          approve: approve,
        ),
      );
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
