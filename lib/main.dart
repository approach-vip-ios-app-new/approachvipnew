import 'bootstrap.dart';
import 'core/config/app_config.dart';
import 'core/config/app_flavor.dart';

Future<void> main() async {
  await bootstrap(
    const AppConfig(
      flavor: AppFlavor.dev,
      useMockData: false,
      authMode: 'firebase',
    ),
  );
}
