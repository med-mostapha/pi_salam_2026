import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/app/salam_app.dart';
import 'package:salam/l10n/language.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

import '../support/auth_data.dart';
import '../support/fake_reporting.dart';
import '../support/local_server.dart';

final class _BrokenStorage extends InMemorySharedPreferencesAsync {
  _BrokenStorage() : super.empty();

  @override
  Future<String?> getString(String key, SharedPreferencesOptions options) =>
      throw PlatformException(code: 'corrupted');
}

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('nothing is saved before the first choice', () async {
    expect(await LanguageStore().read(), isNull);
  });

  test('a language that the app does not know is ignored', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({'language': 'de'});

    expect(await LanguageStore().read(), isNull);
  });

  test('the app still opens when the phone cannot read its settings', () async {
    SharedPreferencesAsyncPlatform.instance = _BrokenStorage();

    expect(await LanguageStore().read(), isNull);
  });

  testWidgets('a choice applies at once and after a restart', (tester) async {
    tester.platformDispatcher.localesTestValue = [const Locale('en')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    Future<void> startApp() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        SalamRoot(
          config: localConfig(8000),
          savedLanguage: await LanguageStore().read(),
          savedSession: savedSession(),
          overrides: FakeReporting().overrides,
        ),
      );
      await tester.pumpAndSettle();
    }

    TextDirection direction(String title) =>
        Directionality.of(tester.element(find.text(title)));

    await startApp();
    expect(direction('Map'), TextDirection.ltr);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(SalamApp)),
    );
    await container.read(languageProvider.notifier).choose(AppLanguage.ar);
    await tester.pumpAndSettle();
    expect(direction('الخريطة'), TextDirection.rtl);

    await startApp();
    expect(direction('الخريطة'), TextDirection.rtl);
  });
}
