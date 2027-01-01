import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/app/router.dart';
import 'package:salam/app/salam_app.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/design/tokens/app_typography.dart';
import 'package:salam/design/widgets/state_views.dart';
import 'package:salam/features/connection/data/connection_repository.dart';

import '../../support/local_server.dart';
import '../../support/open_page.dart';
import '../../support/test_database.dart';

/// Each check waits until the test completes or fails it.
class _FakeRepository implements ConnectionRepository {
  final checks = <Completer<void>>[];

  @override
  Future<void> check() {
    checks.add(Completer<void>());
    return checks.last.future;
  }
}

const _texts = {
  'en': (
    title: 'Server connection',
    connected: 'Connected',
    retry: 'Try again',
    network:
        'The server cannot be reached. '
        'Check your internet connection, then try again.',
  ),
  'fr': (
    title: 'Connexion au serveur',
    connected: 'Connecté',
    retry: 'Réessayer',
    network:
        'Impossible de joindre le serveur. '
        'Vérifiez votre connexion internet, puis réessayez.',
  ),
  'ar': (
    title: 'الاتصال بالخادم',
    connected: 'تم الاتصال',
    retry: 'إعادة المحاولة',
    network:
        'تعذّر الوصول إلى الخادم. '
        'يُرجى التحقق من الاتصال بالإنترنت ثم إعادة المحاولة.',
  ),
};

void main() {
  late _FakeRepository repository;

  setUp(() => repository = _FakeRepository());

  Future<void> openScreen(WidgetTester tester, String language) async {
    tester.platformDispatcher.localesTestValue = [Locale(language)];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(
      ProviderScope(
        retry: neverRetry,
        overrides: [
          ...barePhone,
          appConfigProvider.overrideWithValue(localConfig(8000)),
          connectionRepositoryProvider.overrideWithValue(repository),
        ],
        child: const SalamApp(),
      ),
    );
    await openPage(tester, AppRoutes.serverCheck);
  }

  for (final MapEntry(key: language, value: text) in _texts.entries) {
    testWidgets('$language: loading, error, retry, connected', (tester) async {
      await openScreen(tester, language);

      expect(find.text(text.title), findsOneWidget);
      expect(find.byType(LoadingCards), findsOneWidget);
      expect(find.text(text.retry), findsNothing);
      expect(
        Directionality.of(tester.element(find.text(text.title))),
        language == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      );
      expect(
        Theme.of(tester.element(find.text(text.title))).textTheme.body.height,
        language == 'ar' ? 1.6 : 1.35,
      );

      repository.checks.single.completeError(const NetworkFailure());
      await tester.pumpAndSettle();
      expect(find.text(text.network), findsOneWidget);

      await tester.tap(find.text(text.retry));
      await tester.pump();
      expect(find.byType(LoadingCards), findsOneWidget);
      expect(find.text(text.retry), findsNothing);
      expect(repository.checks, hasLength(2));

      repository.checks.last.complete();
      await tester.pumpAndSettle();
      expect(find.text(text.connected), findsOneWidget);
      expect(find.text('http://127.0.0.1:8000'), findsOneWidget);
      expect(find.text(text.retry), findsNothing);
    });
  }

  testWidgets('a phone in another language gets French', (tester) async {
    await openScreen(tester, 'de');

    expect(find.text('Connexion au serveur'), findsOneWidget);
  });

  testWidgets('each failure has its own text', (tester) async {
    await openScreen(tester, 'en');

    const texts = <ApiFailure, String>{
      TimeoutFailure(): 'taking too long',
      ServerFailure(503): 'has a problem',
      UnexpectedFailure(): 'Something went wrong',
    };
    for (final MapEntry(key: failure, value: text) in texts.entries) {
      repository.checks.last.completeError(failure);
      await tester.pumpAndSettle();
      expect(find.textContaining(text), findsOneWidget, reason: '$failure');

      await tester.tap(find.text('Try again'));
      await tester.pump();
    }
  });

  for (final language in _texts.keys) {
    testWidgets('$language: usable on a small phone with large text', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(320, 480);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await openScreen(tester, language);
      repository.checks.single.completeError(const NetworkFailure());
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });
  }
}
