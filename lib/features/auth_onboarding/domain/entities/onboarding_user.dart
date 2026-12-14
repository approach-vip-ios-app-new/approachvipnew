import 'package:equatable/equatable.dart';

/// Domain entity representing the member during authentication and onboarding.
class OnboardingUser extends Equatable {
  const OnboardingUser({
    required this.id,
    this.name = '',
    this.email = '',
    this.age,
    this.dateOfBirth,
    this.vibes = const [],
    this.hereFor = const [],
    this.bio = '',
    this.inviteCode,
    this.inviteCodes = const [],
    this.referralCode,
    this.photoStatus = 'none',
    this.photoUrl,
    this.photoId,
    this.inviteRedeemed = false,
    this.locationGranted = false,
    this.onboarded = false,
  });

  final String id;
  final String name;
  final String email;
  final int? age;
  final String? dateOfBirth;
  final List<String> vibes;
  final List<String> hereFor;
  final String bio;
  final String? inviteCode;
  final List<String> inviteCodes;
  final String? referralCode;
  final String photoStatus;
  final String? photoUrl;
  final String? photoId;
  final bool inviteRedeemed;
  final bool locationGranted;
  final bool onboarded;

  OnboardingUser copyWith({
    String? id,
    String? name,
    String? email,
    int? age,
    String? dateOfBirth,
    List<String>? vibes,
    List<String>? hereFor,
    String? bio,
    String? inviteCode,
    List<String>? inviteCodes,
    String? referralCode,
    String? photoStatus,
    String? photoUrl,
    String? photoId,
    bool? inviteRedeemed,
    bool? locationGranted,
    bool? onboarded,
  }) {
    return OnboardingUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      age: age ?? this.age,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      vibes: vibes ?? this.vibes,
      hereFor: hereFor ?? this.hereFor,
      bio: bio ?? this.bio,
      inviteCode: inviteCode ?? this.inviteCode,
      inviteCodes: inviteCodes ?? this.inviteCodes,
      referralCode: referralCode ?? this.referralCode,
      photoStatus: photoStatus ?? this.photoStatus,
      photoUrl: photoUrl ?? this.photoUrl,
      photoId: photoId ?? this.photoId,
      inviteRedeemed: inviteRedeemed ?? this.inviteRedeemed,
      locationGranted: locationGranted ?? this.locationGranted,
      onboarded: onboarded ?? this.onboarded,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        age,
        dateOfBirth,
        vibes,
        hereFor,
        bio,
        inviteCode,
        inviteCodes,
        referralCode,
        photoStatus,
        photoUrl,
        photoId,
        inviteRedeemed,
        locationGranted,
        onboarded,
      ];
}
