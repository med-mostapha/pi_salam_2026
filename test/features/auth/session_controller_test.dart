import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/storage/app_database.dart';
import 'package:salam/core/storage/token_store.dart';
import 'package:salam/features/auth/application/my_copies.dart';
import 'package:salam/features/auth/application/session_controller.dart';
import 'package:salam/features/auth/data/auth_repository.dart';
import 'package:salam/features/auth/data/session.dart';
import 'package:salam/features/auth/data/session_store.dart';
import 'package:salam/features/auth/data/user.dart';
import 'package:salam/l10n/language.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../support/auth_data.dart';
import '../../support/fake_auth_repository.dart';
import '../../support/test_database.dart';

void main() {
  late FakeAuthRepository server;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    server = FakeAuthRepository();
  });

  /// Starts the app with what the phone has kept.
  Future<ProviderContainer> restart({AppLanguage? language}) async {
    final saved = await readSavedSession();
    return ProviderContainer.test(
      overrides: [
        brokenDatabase,
        authRepositoryProvider.overrideWithValue(server),
        savedLanguageProvider.overrideWithValue(language),
        savedTokensProvider.overrideWithValue(saved?.tokens),
        savedUserProvider.overrideWithValue(saved?.user),
      ],
    );
  }

  Future<ProviderContainer> signIn([Session? session]) async {
    final container = await restart();
    await container
        .read(sessionProvider.notifier)
        .start(session ?? savedSession(), AppLanguage.en);
    return container;
  }

  User? user(ProviderContainer container) =>
      switch (container.read(sessionProvider)) {
        SignedIn(:final user) => user,
        SignedOut() => null,
      };

  test('nobody is signed in at first', () async {
    final container = await restart();

    expect(user(container), isNull);
    await container.read(sessionProvider.notifier).reload();
    expect(server.calls, isEmpty);
  });

  test('stays signed in after a restart, also without a connection', () async {
    await signIn(savedSession(fullName: 'Mariem'));
    server.failure = const NetworkFailure();
    final container = await restart();
    await container.read(sessionProvider.notifier).reload();

    expect(user(container)!.fullName, 'Mariem');
    expect(container.read(tokenStoreProvider).current!.refresh, 'refresh-1');
  });

  test('takes the changes made on the server, and keeps them', () async {
    await signIn();
    server.user = userJson(fullName: 'Mariem', role: 'agent');
    final container = await restart();
    await container.read(sessionProvider.notifier).reload();

    expect(user(container)!.role, UserRole.agent);
    expect((await UserStore().read())!.fullName, 'Mariem');
  });

  test('gives the server the language of the app when it differs', () async {
    final container = await restart();
    await container
        .read(sessionProvider.notifier)
        .start(savedSession(language: 'fr'), AppLanguage.ar);
    await pumpEventQueue();
    expect(server.calls, ['update user null ar']);
    expect(user(container)!.language, AppLanguage.ar);

    // A change that could not be sent is sent at the next start.
    server.calls.clear();
    final next = await restart(language: AppLanguage.en);
    await next.read(sessionProvider.notifier).reload();
    expect(server.calls, ['read user', 'update user null en']);
  });

  test('the last of two quick choices reaches the server', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final container = await signIn();
    final language = container.read(languageProvider.notifier);
    server.pause = Completer();
    await language.choose(AppLanguage.ar);
    await language.choose(AppLanguage.en);
    server.pause!.complete();
    await pumpEventQueue();

    expect(server.user['language'], 'en');
    expect(user(container)!.language, AppLanguage.en);
  });

  test('the end of the session deletes everything', () async {
    final container = await signIn();
    await container.read(tokenStoreProvider).expire();
    await pumpEventQueue();

    expect(
      container.read(sessionProvider),
      isA<SignedOut>().having((state) => state.hasExpired, 'expired', isTrue),
    );
    expect(await UserStore().read(), isNull);
    expect(await readSavedSession(), isNull);
  });

  test('a profile that arrives after the end is ignored', () async {
    final container = await signIn();
    server.pause = Completer();
    final reload = container.read(sessionProvider.notifier).reload();
    await container.read(tokenStoreProvider).expire();
    server.pause!.complete();
    await reload;

    expect(user(container), isNull);
    expect(await UserStore().read(), isNull);
  });

  test('tokens without a profile, or the reverse, are not a session', () async {
    await signIn();
    await UserStore().clear();
    expect(await readSavedSession(), isNull);

    await signIn();
    await TokenStore().clear();
    expect(await readSavedSession(), isNull);
  });

  for (final failure in [
    null,
    const NetworkFailure(),
    const ServerFailure(500),
  ]) {
    test('sign-out deletes everything, server answer: $failure', () async {
      final container = await signIn();
      server
        ..calls.clear()
        ..failure = failure;
      await container.read(sessionProvider.notifier).signOut();

      expect(server.calls, ['sign out']);
      expect(
        container.read(sessionProvider),
        isA<SignedOut>().having((state) => state.hasExpired, 'expired', false),
      );
      expect(container.read(tokenStoreProvider).current, isNull);
      expect(await UserStore().read(), isNull);
      expect(await TokenStore.readSaved(), isNull);
    });
  }

  test('sign-out does not wait for ever', () {
    fakeAsync((time) {
      late ProviderContainer container;
      unawaited(signIn().then((value) => container = value));
      time.flushMicrotasks();
      server.pause = Completer();

      unawaited(container.read(sessionProvider.notifier).signOut());
      time.elapse(const Duration(seconds: 9));
      expect(user(container), isNotNull);
      time.elapse(const Duration(seconds: 1));
      expect(user(container), isNull);
    });
  });

  test('only a sign-out deletes what the server said', () async {
    final database = testDatabase().open();
    final app = ProviderContainer(
      retry: neverRetry,
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        savedTokensProvider.overrideWithValue(savedSession().tokens),
        savedUserProvider.overrideWithValue(savedSession().user),
      ],
    );
    addTearDown(app.dispose);
    final session = app.read(sessionProvider.notifier);
    Future<int> count() =>
        database.run((db) async => (await db.query('copies')).length);
    await app
        .read(myCopiesProvider)
        .read('list', () async => <Object?>[], (json, _) => json);
    expect(await count(), 1);

    await app.read(tokenStoreProvider).expire();
    await pumpEventQueue();
    expect(app.read(sessionProvider), isA<SignedOut>());
    expect(await count(), 1);

    await session.start(savedSession(), AppLanguage.en);
    await session.signOut();
    expect(await count(), 0);
  });
}
