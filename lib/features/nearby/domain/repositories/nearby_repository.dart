import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/nearby_member.dart';

class HomeDiscoveryData {
  const HomeDiscoveryData({
    required this.cities,
    required this.categories,
    required this.activities,
    required this.pendingRequestCount,
  });

  final List<String> cities;
  final List<HomeCategoryItem> categories;
  final List<HomeActivityPreview> activities;
  final int pendingRequestCount;
}

abstract interface class NearbyRepository {
  Future<Either<Failure, HomeDiscoveryData>> getHomeDiscovery();
  Future<Either<Failure, List<NearbyMember>>> getNearbyMembers({
    double? radiusMiles,
    String? reason,
  });
  Future<Either<Failure, NearbyMember>> getMemberById(String id);
  Future<Either<Failure, NearbyMember>> sendApproach({
    required String memberId,
    required String note,
  });
}
