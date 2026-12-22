import '../../domain/entities/onboarding_user.dart';

class SendCodeResponseDto {
  const SendCodeResponseDto({
    required this.sent,
    required this.cooldownSeconds,
  });

  factory SendCodeResponseDto.fromJson(Map<String, dynamic> json) {
    return SendCodeResponseDto(
      sent: json['sent'] as bool? ?? true,
      cooldownSeconds: (json['cooldownSeconds'] as num?)?.toInt() ?? 60,
    );
  }

  final bool sent;
  final int cooldownSeconds;
}

class VerifyEmailResponseDto {
  const VerifyEmailResponseDto({
    required this.customToken,
    required this.isNewUser,
    required this.onboarded,
    required this.inviteRedeemed,
  });

  factory VerifyEmailResponseDto.fromJson(Map<String, dynamic> json) {
    return VerifyEmailResponseDto(
      customToken: json['customToken'] as String? ?? '',
      isNewUser: json['isNewUser'] as bool? ?? false,
      onboarded: json['onboarded'] as bool? ?? false,
      inviteRedeemed:
          (json['referralApplied'] ?? json['inviteRedeemed']) as bool? ?? false,
    );
  }

  final String customToken;
  final bool isNewUser;
  final bool onboarded;
  final bool inviteRedeemed;
}

class AuthSessionDto {
  const AuthSessionDto({
    required this.uid,
    required this.isNewUser,
    required this.onboarded,
    required this.status,
    required this.inviteRedeemed,
  });

  factory AuthSessionDto.fromJson(Map<String, dynamic> json) {
    return AuthSessionDto(
      uid: json['uid'] as String? ?? '',
      isNewUser: json['isNewUser'] as bool? ?? false,
      onboarded: json['onboarded'] as bool? ?? false,
      status: json['status'] as String? ?? 'active',
      inviteRedeemed:
          (json['referralApplied'] ?? json['inviteRedeemed']) as bool? ?? false,
    );
  }

  final String uid;
  final bool isNewUser;
  final bool onboarded;
  final String status;
  final bool inviteRedeemed;

  bool get isSuspendedOrBanned =>
      status == 'suspended' || status == 'banned';

  OnboardingUser toOnboardingUser({String email = '', String name = ''}) {
    return OnboardingUser(
      id: uid,
      email: email,
      name: name,
      inviteRedeemed: inviteRedeemed,
      onboarded: onboarded,
    );
  }
}

class MeProfileDto {
  const MeProfileDto({
    required this.uid,
    this.publicId,
    this.email = '',
    this.phoneNumber,
    this.status = 'active',
    this.onboarded = false,
    this.inviteRedeemed = false,
    this.referralCode,
    this.referredByCode,
    this.name = '',
    this.age,
    this.vibes = const [],
    this.hereFor = const [],
    this.bio = '',
    this.photoStatus = 'none',
    this.photoUrl,
    this.photoId,
    this.dateOfBirth,
    this.acceptedTermsAt,
    this.fcmTokens = const [],
    this.notificationSettings = const {},
  });

  factory MeProfileDto.fromJson(Map<String, dynamic> json) {
    return MeProfileDto(
      uid: json['uid'] as String? ?? '',
      publicId: json['publicId'] as String?,
      email: json['email'] as String? ?? '',
      phoneNumber: json['phoneNumber'] as String?,
      status: json['status'] as String? ?? 'active',
      onboarded: json['onboarded'] as bool? ?? false,
      inviteRedeemed:
          (json['referralApplied'] ?? json['inviteRedeemed']) as bool? ?? false,
      referralCode: json['referralCode'] as String?,
      referredByCode: json['referredByCode'] as String?,
      name: json['name'] as String? ?? '',
      age: (json['age'] as num?)?.toInt(),
      vibes: (json['vibes'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      hereFor: (json['hereFor'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      bio: json['bio'] as String? ?? '',
      photoStatus: json['photoStatus'] as String? ?? 'none',
      photoUrl: json['photoUrl'] as String?,
      photoId: json['photoId'] as String?,
      dateOfBirth: json['dateOfBirth'] as String?,
      acceptedTermsAt: json['acceptedTermsAt'] as String?,
      fcmTokens: (json['fcmTokens'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      notificationSettings:
          (json['notificationSettings'] as Map<String, dynamic>?) ?? const {},
    );
  }

  final String uid;
  final String? publicId;
  final String email;
  final String? phoneNumber;
  final String status;
  final bool onboarded;
  final bool inviteRedeemed;
  final String? referralCode;
  final String? referredByCode;
  final String name;
  final int? age;
  final List<String> vibes;
  final List<String> hereFor;
  final String bio;
  final String photoStatus;
  final String? photoUrl;
  final String? photoId;
  final String? dateOfBirth;
  final String? acceptedTermsAt;
  final List<String> fcmTokens;
  final Map<String, dynamic> notificationSettings;

  OnboardingUser toOnboardingUser() {
    return OnboardingUser(
      id: uid,
      email: email,
      name: name,
      age: age,
      dateOfBirth: dateOfBirth,
      vibes: vibes,
      hereFor: hereFor,
      bio: bio,
      referralCode: referralCode,
      photoStatus: photoStatus,
      photoUrl: photoUrl,
      photoId: photoId,
      inviteRedeemed: inviteRedeemed,
      onboarded: onboarded,
    );
  }
}

class InviteRedeemResponseDto {
  const InviteRedeemResponseDto({
    required this.redeemed,
    this.inviteCodes = const [],
    this.referralCode,
  });

  factory InviteRedeemResponseDto.fromJson(Map<String, dynamic> json) {
    return InviteRedeemResponseDto(
      redeemed: json['redeemed'] as bool? ?? true,
      inviteCodes: (json['inviteCodes'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      referralCode: json['referralCode'] as String?,
    );
  }

  final bool redeemed;
  final List<String> inviteCodes;
  final String? referralCode;
}

class InviteItemDto {
  const InviteItemDto({
    required this.code,
    required this.redeemed,
    this.redeemedAt,
  });

  factory InviteItemDto.fromJson(Map<String, dynamic> json) {
    return InviteItemDto(
      code: json['code'] as String? ?? '',
      redeemed: json['redeemed'] as bool? ?? false,
      redeemedAt: json['redeemedAt'] as String?,
    );
  }

  final String code;
  final bool redeemed;
  final String? redeemedAt;
}

class UserInvitesDto {
  const UserInvitesDto({
    this.invites = const [],
    this.referralCode,
  });

  factory UserInvitesDto.fromJson(Map<String, dynamic> json) {
    return UserInvitesDto(
      invites: (json['invites'] as List<dynamic>?)
              ?.whereType<Map<String, dynamic>>()
              .map(InviteItemDto.fromJson)
              .toList() ??
          const [],
      referralCode: json['referralCode'] as String?,
    );
  }

  final List<InviteItemDto> invites;
  final String? referralCode;
}

class PhotoUploadResponseDto {
  const PhotoUploadResponseDto({required this.photoStatus});

  factory PhotoUploadResponseDto.fromJson(Map<String, dynamic> json) {
    return PhotoUploadResponseDto(
      photoStatus: json['photoStatus'] as String? ?? 'pending',
    );
  }

  final String photoStatus;
}

class LocationUpdateResponseDto {
  const LocationUpdateResponseDto({
    required this.updated,
    this.updatedAt,
  });

  factory LocationUpdateResponseDto.fromJson(Map<String, dynamic> json) {
    return LocationUpdateResponseDto(
      updated: json['updated'] as bool? ?? true,
      updatedAt: json['updatedAt'] as String?,
    );
  }

  final bool updated;
  final String? updatedAt;
}
