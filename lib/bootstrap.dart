import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/config/app_config.dart';
import 'core/di/injection_container.dart';
import 'core/network/token_provider.dart';
import 'core/routing/app_router.dart';
import 'core/routing/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'features/nearby/presentation/bloc/nearby_bloc.dart';
import 'features/nearby/presentation/bloc/nearby_event.dart';

/// Initializes core dependencies and runs the root widget for the given [config].
Future<void> bootstrap(AppConfig config) async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!config.useMockData && !config.isLocalAuth) {
    await Firebase.initializeApp();
    await FirebaseAppCheck.instance.activate(
      providerAndroid: config.isDev
          ? const AndroidDebugProvider()
          : const AndroidPlayIntegrityProvider(),
      providerApple: config.isDev
          ? const AppleDebugProvider()
          : const AppleAppAttestWithDeviceCheckFallbackProvider(),
    );
  }
  await initDependencies(config: config);

  var initialLocation = AppRoutes.splash;
  if (!config.useMockData) {
    final token = await sl<TokenProvider>().getIdToken();
    if (token != null && token.isNotEmpty) {
      initialLocation = AppRoutes.nearby;
    }
  }

  final router = AppRouter.createRouter(initialLocation: initialLocation);
  runApp(ApproachableApp(router: router));
}

class ApproachableApp extends StatelessWidget {
  const ApproachableApp({super.key, required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<NearbyBloc>(
      create: (_) => sl<NearbyBloc>()..add(const HomeDiscoveryRequested()),
      child: MaterialApp.router(
        title: 'Approachable',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: router,
      ),
    );
  }
}
