import 'package:get_it/get_it.dart';

import '../config/app_config.dart';

final sl = GetIt.instance;

/// Registers core services, repositories, use cases, and BLoCs.
Future<void> initDependencies({required AppConfig config}) async {
  if (!sl.isRegistered<AppConfig>()) {
    sl.registerSingleton<AppConfig>(config);
  }

  // Feature registrations will be added here as each feature is built.
}
