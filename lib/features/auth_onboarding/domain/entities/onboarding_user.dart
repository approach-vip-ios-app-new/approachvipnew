import 'package:equatable/equatable.dart';

/// Domain entity representing the member during authentication and onboarding.
class OnboardingUser extends Equatable {
  const OnboardingUser({
    required this.id,
    this.name = '',
    this.email = '',
    this.age,
    this.vibes = const [],
    this.hereFor = const [],
    this.bio = '',
    this.inviteCode,
    this.inviteRedeemed = false,
    this.locationGranted = false,
    this.onboarded = false,
  });

  final String id;
  final String name;
  final String email;
  final int? age;
  final List<String> vibes;
  final List<String> hereFor;
  final String bio;
  final String? inviteCode;
  final bool inviteRedeemed;
  final bool locationGranted;
  final bool onboarded;

  OnboardingUser copyWith({
    String? id,
    String? name,
    String? email,
    int? age,
    List<String>? vibes,
    List<String>? hereFor,
    String? bio,
    String? inviteCode,
    bool? inviteRedeemed,
    bool? locationGranted,
    bool? onboarded,
  }) {
    return OnboardingUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      age: age ?? this.age,
      vibes: vibes ?? this.vibes,
      hereFor: hereFor ?? this.hereFor,
      bio: bio ?? this.bio,
      inviteCode: inviteCode ?? this.inviteCode,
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
        vibes,
        hereFor,
        bio,
        inviteCode,
        inviteRedeemed,
        locationGranted,
        onboarded,
      ];
}
