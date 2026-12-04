import 'package:flutter_test/flutter_test.dart';

import 'package:approachable/bootstrap.dart';
import 'package:approachable/core/routing/app_router.dart';

void main() {
  testWidgets('ApproachableApp renders 5-tab shell and switches tabs', (
    tester,
  ) async {
    final router = AppRouter.createRouter();
    await tester.pumpWidget(ApproachableApp(router: router));
    await tester.pumpAndSettle();

    expect(find.text('Live map & go-live controls'), findsOneWidget);
    expect(find.text('Home'), findsNWidgets(2)); // placeholder title + tab
    expect(find.text('Scan'), findsOneWidget);
    expect(find.text('Activities'), findsOneWidget);
    expect(find.text('Chats'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    await tester.tap(find.text('Scan'));
    await tester.pumpAndSettle();
    expect(find.text('Discover nearby live members'), findsOneWidget);

    await tester.tap(find.text('Chats'));
    await tester.pumpAndSettle();
    expect(find.text('Connections & messages'), findsOneWidget);
  });
}
