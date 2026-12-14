import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/token_provider.dart';
import '../../../auth_onboarding/data/datasources/auth_onboarding_remote_datasource.dart';
import '../../domain/entities/member_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_mock_datasource.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(
    this._dataSource, {
    this._remoteDataSource,
    this._tokenProvider,
    this._useMockData = true,
  });

  final ProfileMockDataSource _dataSource;
  final AuthOnboardingRemoteDataSource? _remoteDataSource;
  final TokenProvider? _tokenProvider;
  final bool _useMockData;

  String _initialsFor(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'AP';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Future<Either<Failure, MemberProfile>> getProfile() async {
    if (!_useMockData && _remoteDataSource != null) {
      final meResult = await _remoteDataSource.getMe();
      return meResult.fold(
        Left.new,
        (me) async {
          final invitesResult = await _remoteDataSource.getInvites();
          final invites = invitesResult.fold(
            (_) => const <InviteCodeItem>[],
            (dto) => dto.invites
                .map((i) => InviteCodeItem(code: i.code, used: i.redeemed))
                .toList(),
          );
          final referral = invitesResult.fold(
            (_) => me.referralCode ?? '',
            (dto) => dto.referralCode ?? me.referralCode ?? '',
          );

          return Right(
            MemberProfile(
              id: me.uid,
              name: me.name.isNotEmpty ? me.name : 'Member',
              age: me.age ?? 18,
              initials: _initialsFor(me.name),
              imageUrl: me.photoUrl,
              vibes: me.vibes,
              bio: me.bio,
              referralCode: referral,
              invites: invites,
            ),
          );
        },
      );
    }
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
    if (!_useMockData && _tokenProvider != null) {
      await _tokenProvider.signOut();
    }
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
