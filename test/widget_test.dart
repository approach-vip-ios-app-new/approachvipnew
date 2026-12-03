import 'package:flutter_test/flutter_test.dart';

import 'package:approachable/bootstrap.dart';
import 'package:approachable/core/routing/app_router.dart';

void main() {
  testWidgets('ApproachableApp renders initial route', (tester) async {
    final router = AppRouter.createRouter();
    await tester.pumpWidget(ApproachableApp(router: router));
    await tester.pumpAndSettle();

    expect(find.text('Approachable'), findsOneWidget);
  });
}
