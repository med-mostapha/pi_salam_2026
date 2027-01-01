import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/app/router.dart';
import 'package:salam/app/salam_app.dart';
import 'package:salam/l10n/language.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../support/local_server.dart';
import '../../support/open_page.dart';
import '../../support/test_database.dart';

void main() {
  testWidgets('the language can be changed before the sign-in', (tester) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    await tester.pumpWidget(
      SalamRoot(
        overrides: [noDatabase],
        config: localConfig(8000),
        savedLanguage: AppLanguage.fr,
      ),
    );
    await openPage(tester, AppRoutes.welcome);
    expect(find.text('Continuer'), findsOneWidget);
    expect(
      find.descendant(
        of: find.widgetWithText(ListTile, 'Français'),
        matching: find.byIcon(Icons.check),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();

    expect(find.text('متابعة'), findsOneWidget);
    expect(await LanguageStore().read(), AppLanguage.ar);
  });
}
