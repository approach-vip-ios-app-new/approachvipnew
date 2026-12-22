import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/activity_item.dart';

typedef ActivitiesBundle = ({
  List<ActivityItem> activities,
  List<PartnerSpot> partnerSpots,
  List<PopularCafe> popularCafes,
});

abstract class ActivitiesRepository {
  Future<Either<Failure, ActivitiesBundle>> getActivities();

  Future<Either<Failure, ActivityItem>> getActivityDetail(String id);

  Future<Either<Failure, ActivityItem>> toggleRsvp({
    required String activityId,
    required bool cancel,
  });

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
  });

  Future<Either<Failure, ActivityItem>> cancelActivity(String activityId);

  Future<Either<Failure, ActivityItem>> respondToGuest({
    required String activityId,
    required String guestId,
    required bool approve,
  });
}
