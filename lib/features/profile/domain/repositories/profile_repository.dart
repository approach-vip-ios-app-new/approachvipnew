import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/member_profile.dart';

/// Domain contract for member profile, invites, settings, and account actions.
abstract interface class ProfileRepository {
  Future<Either<Failure, MemberProfile>> getProfile();
  Future<Either<Failure, MemberProfile>> toggleOnlineAllDay(bool enabled);
  Future<Either<Failure, MemberProfile>> toggleGhostMode(bool enabled);
  Future<Either<Failure, MemberProfile>> updateApproachFilters({
    int? minAge,
    int? maxAge,
    bool clearMaxAge = false,
    bool? sharedVibesOnly,
  });
  Future<Either<Failure, MemberProfile>> unblockMember(String userId);
  Future<Either<Failure, void>> signOut();
  Future<Either<Failure, void>> deleteAccount(String confirmation);
}
