import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salam/core/storage/token_store.dart';
import 'package:salam/core/storage/tokens.dart';

const _first = Tokens(access: 'a1', refresh: 'r1');
const _second = Tokens(access: 'a2', refresh: 'r2');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('with a working safe', () {
    setUp(() => FlutterSecureStorage.setMockInitialValues({}));

    test('nothing is saved before the first sign-in', () async {
      expect(await TokenStore.readSaved(), isNull);
    });

    test('new tokens replace the old ones, also after a restart', () async {
      final store = TokenStore();
      await store.start(_first);
      await store.replace(_second);

      expect(store.current, _second);
      final saved = await TokenStore.readSaved();
      expect(saved!.access, 'a2');
      expect(saved.refresh, 'r2');
    });

    test('clear forgets the tokens, also after a restart', () async {
      final store = TokenStore();
      await store.start(_first);
      await store.clear();

      expect(store.current, isNull);
      expect(await TokenStore.readSaved(), isNull);
    });

    test('only a sign-in and a sign-out change the session', () async {
      final store = TokenStore();
      await store.start(_first);
      final session = store.session;

      await store.replace(_second);
      expect(store.session, session);
      await store.clear();
      expect(store.session, isNot(session));
    });

    test('the end of the session is announced once it is cleared', () async {
      final store = TokenStore(current: _first);
      final seen = <Tokens?>[];
      final subscription = store.expirations.listen(
        (_) => seen.add(store.current),
      );
      addTearDown(subscription.cancel);

      await store.expire();
      expect(seen, [null]);
    });
  });

  test('damaged content counts as signed out', () async {
    for (final content in ['', '{', '[]', '{"access": "a1"}']) {
      FlutterSecureStorage.setMockInitialValues({'tokens': content});
      expect(await TokenStore.readSaved(), isNull, reason: content);
    }
  });

  test('a broken safe never stops the app', () async {
    FlutterSecureStoragePlatform.instance = _BrokenSafe();
    expect(await TokenStore.readSaved(), isNull);

    final store = TokenStore();
    await store.start(_first);
    expect(store.current, _first);
    await store.clear();
    expect(store.current, isNull);
  });
}

class _BrokenSafe extends FlutterSecureStoragePlatform {
  @override
  Object? noSuchMethod(Invocation invocation) =>
      Future<String?>.error(PlatformException(code: 'broken'));
}
