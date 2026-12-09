import '../../domain/entities/member_profile.dart';

/// In-memory mock datasource for the Profile screen prior to Firebase wiring.
class ProfileMockDataSource {
  MemberProfile _profile = const MemberProfile(
    id: 'member-1',
    name: 'Emily',
    age: 26,
    initials: 'EC',
    vibes: ['Founder', 'Creative'],
    bio: 'Entrepreneur and creative thinker with a love for travel.',
    referralCode: 'APPR-EM26',
    invites: [
      InviteCodeItem(code: 'APPR-7K2Q', used: true),
      InviteCodeItem(code: 'APPR-M4XD'),
      InviteCodeItem(code: 'APPR-9HTB'),
    ],
    blockedMembers: [
      BlockedMemberItem(id: 'blocked-1', name: 'Blocked member'),
    ],
  );

  Future<MemberProfile> getProfile() async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    return _profile;
  }

  Future<MemberProfile> toggleOnlineAllDay(bool enabled) async {
    _profile = _profile.copyWith(onlineAllDay: enabled);
    return _profile;
  }

  Future<MemberProfile> toggleGhostMode(bool enabled) async {
    _profile = _profile.copyWith(ghostMode: enabled);
    return _profile;
  }

  Future<MemberProfile> updateApproachFilters({
    int? minAge,
    int? maxAge,
    bool clearMaxAge = false,
    bool? sharedVibesOnly,
  }) async {
    _profile = _profile.copyWith(
      minAge: minAge,
      maxAge: maxAge,
      clearMaxAge: clearMaxAge,
      sharedVibesOnly: sharedVibesOnly,
    );
    return _profile;
  }

  Future<MemberProfile> unblockMember(String userId) async {
    _profile = _profile.copyWith(
      blockedMembers:
          _profile.blockedMembers.where((b) => b.id != userId).toList(),
    );
    return _profile;
  }

  Future<void> signOut() async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
  }

  Future<void> deleteAccount() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }
}
