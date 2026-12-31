import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salam/app/router.dart';
import 'package:salam/app/salam_app.dart';

/// Goes straight to a page of the running app.
Future<void> openPage(WidgetTester tester, String route) async {
  ProviderScope.containerOf(tester.element(find.byType(SalamApp)))
      .read(routerProvider)
      .go(route);
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}
