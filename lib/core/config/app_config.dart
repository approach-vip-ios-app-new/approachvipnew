import 'package:equatable/equatable.dart';

import 'app_flavor.dart';

/// Environment and remote-configurable defaults matching `config/app` in Firestore.
class AppConfig extends Equatable {
  const AppConfig({
    required this.flavor,
    this.nearbyRadiusMiles = 1.0,
    this.proximityFeet = 200,
    this.liveDurationsMinutes = const [60, 120, 0], // 0 = until turned off
    this.waveDailyLimit = 10,
  });

  final AppFlavor flavor;
  final double nearbyRadiusMiles;
  final int proximityFeet;
  final List<int> liveDurationsMinutes;
  final int waveDailyLimit;

  bool get isDev => flavor == AppFlavor.dev;
  bool get isProd => flavor == AppFlavor.prod;

  @override
  List<Object?> get props => [
        flavor,
        nearbyRadiusMiles,
        proximityFeet,
        liveDurationsMinutes,
        waveDailyLimit,
      ];
}
