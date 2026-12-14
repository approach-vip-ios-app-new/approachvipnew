import 'package:equatable/equatable.dart';

import 'app_flavor.dart';

/// Environment and remote-configurable defaults matching `config/app` in Firestore.
class AppConfig extends Equatable {
  const AppConfig({
    required this.flavor,
    this.apiBaseUrl = 'https://debian-explains-carries-enhancements.trycloudflare.com/api/v1/',
    this.useMockData = true,
    this.authMode = 'firebase',
    this.nearbyRadiusMiles = 1.0,
    this.proximityFeet = 200,
    this.liveDurationsMinutes = const [60, 120, 0], // 0 = until turned off
    this.waveDailyLimit = 10,
  });

  final AppFlavor flavor;
  final String apiBaseUrl;
  final bool useMockData;
  final String authMode;
  final double nearbyRadiusMiles;
  final int proximityFeet;
  final List<int> liveDurationsMinutes;
  final int waveDailyLimit;

  bool get isDev => flavor == AppFlavor.dev;
  bool get isProd => flavor == AppFlavor.prod;
  bool get isLocalAuth => authMode == 'local';

  @override
  List<Object?> get props => [
    flavor,
    apiBaseUrl,
    useMockData,
    authMode,
    nearbyRadiusMiles,
    proximityFeet,
    liveDurationsMinutes,
    waveDailyLimit,
  ];
}
