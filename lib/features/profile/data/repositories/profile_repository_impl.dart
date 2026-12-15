import 'package:dartz/dartz.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/realtime_events_service.dart';
import '../../../../core/network/token_provider.dart';
import '../../../auth_onboarding/data/datasources/auth_onboarding_remote_datasource.dart';
import '../../../nearby/data/datasources/live_remote_datasource.dart';
import '../../domain/entities/member_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_mock_datasource.dart';
import '../datasources/profile_remote_datasource.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(
    this._dataSource, {
    this._remoteDataSource,
    this._profileRemoteDataSource,
    this._tokenProvider,
    this._useMockData = true,
  });

  final ProfileMockDataSource _dataSource;
  final AuthOnboardingRemoteDataSource? _remoteDataSource;
  final ProfileRemoteDataSource? _profileRemoteDataSource;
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

          var blocked = const <BlockedMemberItem>[];
          final profileRemote = _profileRemoteDataSource;
          if (profileRemote != null) {
            final blocksRes = await profileRemote.getBlocks();
            blocked = blocksRes.fold(
              (_) => const <BlockedMemberItem>[],
              (json) {
                final raw = json['members'] ??
                    json['blocks'] ??
                    json['blocked'] ??
                    json['blockedMembers'] ??
                    json['blocked_members'] ??
                    json['results'] ??
                    json['items'] ??
                    json['data'];
                if (raw is! List) return const <BlockedMemberItem>[];
                return [
                  for (final item in raw)
                    if (item is Map<String, dynamic>)
                      () {
                        final member = item['member'] as Map<String, dynamic>? ??
                            item['blockedMember'] as Map<String, dynamic>? ??
                            item['blocked_member'] as Map<String, dynamic>?;
                        final source = member ?? item;
                        return BlockedMemberItem(
                          id: (source['memberId'] ??
                                  source['member_id'] ??
                                  source['publicId'] ??
                                  source['public_id'] ??
                                  item['memberId'] ??
                                  item['member_id'] ??
                                  source['id'] ??
                                  item['id'] ??
                                  '')
                              .toString(),
                          name: (source['name'] ??
                                  item['name'] ??
                                  source['displayName'] ??
                                  'Member')
                              .toString(),
                        );
                      }(),
                ];
              },
            );
          }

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
              blockedMembers: blocked,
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
    if (!_useMockData && _profileRemoteDataSource != null) {
      final res = await _profileRemoteDataSource.unblockMember(userId);
      return res.fold(
        Left.new,
        (_) => getProfile(),
      );
    }
    final profile = await _dataSource.unblockMember(userId);
    return Right(profile);
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    // 1. Stop live session while the auth token is still present.
    if (!_useMockData && sl.isRegistered<LiveRemoteDataSource>()) {
      await sl<LiveRemoteDataSource>().stopLive();
    }
    // 2. Close the WebSocket connection.
    if (!_useMockData && sl.isRegistered<RealtimeEventsService>()) {
      await sl<RealtimeEventsService>().disconnect();
    }
    // 3. Delete the saved token and local data.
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
    if (!_useMockData && _profileRemoteDataSource != null) {
      final res = await _profileRemoteDataSource.deleteAccount();
      return res.fold(
        Left.new,
        (_) async {
          if (_tokenProvider != null) {
            await _tokenProvider.signOut();
          }
          return const Right(null);
        },
      );
    }
    await _dataSource.deleteAccount();
    return const Right(null);
  }
}
