/// Named route paths for GoRouter navigation and deep linking.
abstract final class AppRoutes {
  // Onboarding & Auth (M1, M2, M3)
  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String signIn = '/sign-in';
  static const String inviteCode = '/invite';
  static const String signUp = '/sign-up';
  static const String profileSetup = '/profile-setup';
  static const String locationPermission = '/permissions';
  static const String accountBlocked = '/account-blocked';

  // Main 5-Tab Shell
  static const String nearby = '/nearby';
  static const String scan = '/scan';
  static const String activities = '/activities';
  static const String chats = '/chats';
  static const String profile = '/profile';

  // Feature Detail & Modal Routes
  static const String scanResults = '/scan/results';
  static const String memberProfile = '/member/:id';
  static const String waveSent = '/waves/sent';
  static const String incomingWaves = '/waves/incoming';
  static const String connected = '/waves/connected';
  static const String chatDetail = '/chat/:id';
  static const String activityDetail = '/activities/:id';
  static const String hostActivity = '/activities/host';
  static const String editActivity = '/activities/:id/edit';
  static const String activityGuests = '/activities/:id/guests';
  static const String settings = '/settings';
  static const String blockedMembers = '/profile/blocked';
  static const String safetyReport = '/safety';
}
