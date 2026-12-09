import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:approachable/bootstrap.dart';
import 'package:approachable/core/config/app_config.dart';
import 'package:approachable/core/config/app_flavor.dart';
import 'package:approachable/core/di/injection_container.dart';
import 'package:approachable/core/routing/app_router.dart';
import 'package:approachable/core/routing/app_routes.dart';

void main() {
  setUpAll(() async {
    await initDependencies(config: const AppConfig(flavor: AppFlavor.dev));
  });

  testWidgets('ApproachableApp starts on Splash and navigates to Welcome', (
    tester,
  ) async {
    final router = AppRouter.createRouter(initialLocation: AppRoutes.splash);
    await tester.pumpWidget(ApproachableApp(router: router));
    await tester.pumpAndSettle();

    expect(find.text('Approachable'), findsOneWidget);
    expect(find.text('Los Angeles'), findsOneWidget);
    expect(find.text('Tap to continue'), findsOneWidget);

    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Washington, DC'), findsOneWidget);

    await tester.tap(find.text('Tap to continue'));
    await tester.pumpAndSettle();

    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Create an account'), findsOneWidget);
    expect(find.text('I have an invite code'), findsNothing);
  });

  testWidgets('ApproachableApp renders 5-tab shell and switches tabs', (
    tester,
  ) async {
    final router = AppRouter.createRouter(initialLocation: AppRoutes.nearby);
    await tester.pumpWidget(ApproachableApp(router: router));
    await tester.pumpAndSettle();

    expect(find.text('YOUR CITY. YOUR PEOPLE.'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Scan'), findsOneWidget);
    expect(find.text('Activities'), findsOneWidget);
    expect(find.text('Chats'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    await tester.tap(find.text('Scan'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Tap to discover'), findsOneWidget);

    await tester.tap(find.text('Activities'));
    await tester.pumpAndSettle();
    expect(find.text('All cities'), findsOneWidget);
    expect(find.text('Le Diplomate'), findsOneWidget);

    await tester.tap(find.text('Chats'));
    await tester.pumpAndSettle();
    expect(find.text('COMMUNITY & SUPPORT'), findsOneWidget);
    expect(find.text('Community chat'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Emily, 26'), findsOneWidget);
    expect(find.text('Edit Profile'), findsOneWidget);
  });
}
