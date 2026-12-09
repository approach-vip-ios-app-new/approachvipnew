import 'package:equatable/equatable.dart';

class InviteCodeItem extends Equatable {
  const InviteCodeItem({
    required this.code,
    this.used = false,
  });

  final String code;
  final bool used;

  @override
  List<Object?> get props => [code, used];
}

class BlockedMemberItem extends Equatable {
  const BlockedMemberItem({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}

class HostedActivityItem extends Equatable {
  const HostedActivityItem({
    required this.id,
    required this.title,
    required this.status,
  });

  final String id;
  final String title;
  final String status;

  @override
  List<Object?> get props => [id, title, status];
}

/// Domain entity representing the signed-in member's profile and settings.
class MemberProfile extends Equatable {
  const MemberProfile({
    required this.id,
    required this.name,
    required this.age,
    this.initials = 'EC',
    this.imageUrl,
    this.vibes = const [],
    this.bio = '',
    this.referralCode = '',
    this.invites = const [],
    this.onlineAllDay = false,
    this.ghostMode = false,
    this.minAge = 18,
    this.maxAge,
    this.sharedVibesOnly = false,
    this.blockedMembers = const [],
    this.hostedActivities = const [],
  });

  final String id;
  final String name;
  final int age;
  final String initials;
  final String? imageUrl;
  final List<String> vibes;
  final String bio;
  final String referralCode;
  final List<InviteCodeItem> invites;
  final bool onlineAllDay;
  final bool ghostMode;
  final int minAge;
  final int? maxAge;
  final bool sharedVibesOnly;
  final List<BlockedMemberItem> blockedMembers;
  final List<HostedActivityItem> hostedActivities;

  MemberProfile copyWith({
    String? id,
    String? name,
    int? age,
    String? initials,
    String? imageUrl,
    List<String>? vibes,
    String? bio,
    String? referralCode,
    List<InviteCodeItem>? invites,
    bool? onlineAllDay,
    bool? ghostMode,
    int? minAge,
    int? maxAge,
    bool clearMaxAge = false,
    bool? sharedVibesOnly,
    List<BlockedMemberItem>? blockedMembers,
    List<HostedActivityItem>? hostedActivities,
  }) {
    return MemberProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      age: age ?? this.age,
      initials: initials ?? this.initials,
      imageUrl: imageUrl ?? this.imageUrl,
      vibes: vibes ?? this.vibes,
      bio: bio ?? this.bio,
      referralCode: referralCode ?? this.referralCode,
      invites: invites ?? this.invites,
      onlineAllDay: onlineAllDay ?? this.onlineAllDay,
      ghostMode: ghostMode ?? this.ghostMode,
      minAge: minAge ?? this.minAge,
      maxAge: clearMaxAge ? null : (maxAge ?? this.maxAge),
      sharedVibesOnly: sharedVibesOnly ?? this.sharedVibesOnly,
      blockedMembers: blockedMembers ?? this.blockedMembers,
      hostedActivities: hostedActivities ?? this.hostedActivities,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        age,
        initials,
        imageUrl,
        vibes,
        bio,
        referralCode,
        invites,
        onlineAllDay,
        ghostMode,
        minAge,
        maxAge,
        sharedVibesOnly,
        blockedMembers,
        hostedActivities,
      ];
}
