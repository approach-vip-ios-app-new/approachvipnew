/// Named route paths for GoRouter navigation and deep linking.
abstract final class AppRoutes {
  static const String splash = '/';
  static const String inviteCode = '/invite';
  static const String signIn = '/sign-in';
  static const String dobCheck = '/dob-check';
  static const String profileSetup = '/profile-setup';
  static const String permissions = '/permissions';

  // Main authenticated shell routes
  static const String nearby = '/nearby';
  static const String map = '/map';
  static const String waves = '/waves';
  static const String waveDetail = '/waves/:id';
  static const String chats = '/chats';
  static const String chatDetail = '/chat/:id';
  static const String activities = '/activities';
  static const String activityDetail = '/activities/:id';
  static const String profile = '/profile';
  static const String notificationSettings = '/settings/notifications';
}
