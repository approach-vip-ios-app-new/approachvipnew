import '../../domain/entities/onboarding_user.dart';

/// In-memory mock datasource for UI & onboarding flow testing prior to Firebase wiring.
class AuthOnboardingMockDataSource {
  OnboardingUser _currentUser = const OnboardingUser(id: 'mock-user-1');

  Future<OnboardingUser> signInWithPassword({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    _currentUser = _currentUser.copyWith(
      email: email.trim().toLowerCase(),
      onboarded: true,
    );
    return _currentUser;
  }

  Future<void> sendEmailCode({
    required String email,
    String? name,
    String? inviteCode,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    _currentUser = _currentUser.copyWith(
      email: email.trim().toLowerCase(),
      name: name?.trim() ?? _currentUser.name,
      inviteCode: inviteCode?.trim().toUpperCase(),
    );
  }

  Future<OnboardingUser> verifyEmailCode({
    required String email,
    required String code,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    _currentUser = _currentUser.copyWith(
      email: email.trim().toLowerCase(),
    );
    return _currentUser;
  }

  Future<OnboardingUser> signUpWithPassword({
    required String name,
    required String email,
    required String password,
    String? inviteCode,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    _currentUser = _currentUser.copyWith(
      name: name.trim(),
      email: email.trim().toLowerCase(),
      inviteCode: inviteCode?.trim().toUpperCase(),
      inviteRedeemed: inviteCode != null && inviteCode.trim().isNotEmpty,
    );
    return _currentUser;
  }

  Future<OnboardingUser> redeemInviteCode(String code) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final normalized = code.trim().toUpperCase();
    _currentUser = _currentUser.copyWith(
      inviteCode: normalized,
      inviteRedeemed: true,
    );
    return _currentUser;
  }

  Future<OnboardingUser> saveProfileSetup({
    required String name,
    required int age,
    required List<String> vibes,
    required List<String> hereFor,
    required String bio,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    _currentUser = _currentUser.copyWith(
      name: name.trim(),
      age: age,
      vibes: vibes,
      hereFor: hereFor,
      bio: bio.trim(),
      onboarded: true,
    );
    return _currentUser;
  }

  Future<OnboardingUser> requestLocationPermission() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    _currentUser = _currentUser.copyWith(locationGranted: true);
    return _currentUser;
  }
}
