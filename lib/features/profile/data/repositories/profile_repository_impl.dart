import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/member_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_mock_datasource.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._dataSource);

  final ProfileMockDataSource _dataSource;

  @override
  Future<Either<Failure, MemberProfile>> getProfile() async {
    final profile = await _dataSource.getProfile();
    return Right(profile);
  }

  @override
  Future<Either<Failure, MemberProfile>> toggleOnlineAllDay(
    bool enabled,
  ) async {
    final profile = await _dataSource.toggleOnlineAllDay(enabled);
    return Right(profile);
  }

  @override
  Future<Either<Failure, MemberProfile>> toggleGhostMode(bool enabled) async {
    final profile = await _dataSource.toggleGhostMode(enabled);
    return Right(profile);
  }

  @override
  Future<Either<Failure, MemberProfile>> updateApproachFilters({
    int? minAge,
    int? maxAge,
    bool clearMaxAge = false,
    bool? sharedVibesOnly,
  }) async {
    final profile = await _dataSource.updateApproachFilters(
      minAge: minAge,
      maxAge: maxAge,
      clearMaxAge: clearMaxAge,
      sharedVibesOnly: sharedVibesOnly,
    );
    return Right(profile);
  }

  @override
  Future<Either<Failure, MemberProfile>> unblockMember(String userId) async {
    final profile = await _dataSource.unblockMember(userId);
    return Right(profile);
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    await _dataSource.signOut();
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> deleteAccount(String confirmation) async {
    if (confirmation.trim() != 'DELETE') {
      return const Left(
        ValidationFailure('Type DELETE to permanently remove your account.'),
      );
    }
    await _dataSource.deleteAccount();
    return const Right(null);
  }
}
