import 'package:dartz/dartz.dart';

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

  String _formatStartsAt(DateTime dt) {
    final local = dt.toLocal();
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final wd = weekdays[local.weekday - 1];
    final mo = months[local.month - 1];
    final hour12 = local.hour == 0 ? 12 : (local.hour > 12 ? local.hour - 12 : local.hour);
    final amPm = local.hour >= 12 ? 'PM' : 'AM';
    final min = local.minute.toString().padLeft(2, '0');
    return '$wd, $mo ${local.day} · $hour12:$min $amPm';
  }

  ActivityItem _mapActivity(Map<String, dynamic> json) {
    final startsRaw = json['startsAt']?.toString();
    final parsedStarts = startsRaw != null ? DateTime.tryParse(startsRaw) : null;
    final startsAt = parsedStarts ?? DateTime.now();
    final startsLabel = parsedStarts != null
        ? _formatStartsAt(parsedStarts)
        : (startsRaw ?? '');
    final catRaw = json['category'];
    final category = catRaw is Map<String, dynamic>
        ? (catRaw['name']?.toString() ?? 'Social')
        : (catRaw?.toString() ?? 'Social');
    final organiser = json['organiser'] as Map<String, dynamic>? ?? const {};
    final orgNameRaw =
        (organiser['name'] ?? json['organiserName'] ?? 'Approachable')
            .toString()
            .trim();
    final orgName = orgNameRaw.isEmpty
        ? 'Approachable'
        : '${orgNameRaw[0].toUpperCase()}${orgNameRaw.substring(1)}';
    final initials = orgName.isEmpty
        ? 'AP'
        : orgName.substring(0, orgName.length >= 2 ? 2 : 1).toUpperCase();
    final contactParts = [
      if (organiser['phone'] != null && organiser['phone'].toString().trim().isNotEmpty)
        organiser['phone'].toString().trim(),
      if (organiser['email'] != null && organiser['email'].toString().trim().isNotEmpty)
        organiser['email'].toString().trim(),
      if (organiser['website'] != null &&
          organiser['website'].toString().trim().isNotEmpty)
        organiser['website'].toString().trim(),
    ];
    final venue = (json['venueName'] ?? '').toString().trim();
    final city = (json['city'] ?? '').toString().trim();
    final address = (json['address'] ?? '').toString().trim();

    return ActivityItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Activity').toString(),
      category: category,
      city: city.isNotEmpty ? city : (venue.isNotEmpty ? venue : address),
      area: venue.isNotEmpty ? venue : address,
      startsAt: startsAt,
      startsAtLabel: startsLabel,
      hostId: 'admin',
      hostName: orgName,
      hostInitials: initials,
      description: (json['description'] ?? '').toString(),
      secretAddress: address,
      hostNotes: contactParts.join('\n'),
      requiresApproval: false,
      isCancelled: json['status'] == 'cancelled',
    );
  }

  @override
  Future<Either<Failure, ActivitiesBundle>> getActivities() async {
    if (!_useMockData && _remoteDataSource != null) {
      final res = await _remoteDataSource.getActivities();
      return res.map((json) {
        final raw = json['activities'] ?? json['results'];
        final items = <ActivityItem>[];
        if (raw is List) {
          for (final item in raw) {
            if (item is Map<String, dynamic>) {
              items.add(_mapActivity(item));
            }
          }
        }
        return (
          activities: items,
          partnerSpots: const <PartnerSpot>[],
          popularCafes: const <PopularCafe>[],
        );
      });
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
  }) async {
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
