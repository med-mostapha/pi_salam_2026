import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/app/router.dart';
import 'package:salam/app/salam_app.dart';
import 'package:salam/design/tokens/app_colors.dart';

import '../support/local_server.dart';
import '../support/open_page.dart';
import '../support/test_database.dart';

/// Lets real network events reach the app until [finder] matches.
Future<void> _pumpUntil(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 20));
  }
  expect(finder, findsOneWidget);
}

void main() {
  testWidgets('the bars of Android are white with dark icons', (tester) async {
    await tester.pumpWidget(
      SalamRoot(overrides: [noDatabase], config: localConfig(8000)),
    );
    await tester.pumpAndSettle();

    final bars = SystemChrome.latestStyle!;
    expect(bars.statusBarIconBrightness, Brightness.dark);
    expect(bars.systemNavigationBarIconBrightness, Brightness.dark);
    expect(bars.systemNavigationBarColor, AppColors.white);
    // Without this, Android 15 and later draws a dark bar behind the buttons.
    expect(bars.systemNavigationBarContrastEnforced, isFalse);
  });

  testWidgets('the real app follows a server that stops and comes back', (
    tester,
  ) async {
    // The test framework blocks real requests by default.
    HttpOverrides.global = null;
    tester.platformDispatcher.localesTestValue = [const Locale('en')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    var isReady = true;
    final server = (await tester.runAsync(
      () => startLocalServer(
        (request) => isReady
            ? request.answerJson(200, {'status': 'ok'})
            : request.answerJson(503, {'status': 'unavailable'}),
      ),
    ))!;
    final config = localConfig(server.port);
    Future<void> startApp() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        SalamRoot(overrides: [noDatabase], config: config),
      );
      await openPage(tester, AppRoutes.serverCheck);
    }

    await startApp();
    await _pumpUntil(tester, find.text('Connected'));

    // A new start of the app while the database is down.
    isReady = false;
    await startApp();
    await _pumpUntil(tester, find.textContaining('has a problem'));

    isReady = true;
    await tester.tap(find.text('Try again'));
    await _pumpUntil(tester, find.text('Connected'));

    // The server itself is stopped.
    await tester.runAsync(() => server.close(force: true));
    await startApp();
    await _pumpUntil(tester, find.textContaining('cannot be reached'));
    expect(find.text('Try again'), findsOneWidget);
  });
}
