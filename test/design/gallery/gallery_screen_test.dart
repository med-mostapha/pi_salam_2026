import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/app/salam_app.dart';
import 'package:salam/design/gallery/gallery_screen.dart';
import 'package:salam/design/widgets/salam_fields.dart';
import 'package:salam/l10n/language.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../support/auth_data.dart';
import '../../support/local_server.dart';
import '../../support/test_database.dart';

void main() {
  testWidgets('the language and the text size can be changed', (tester) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    tester.platformDispatcher.textScaleFactorTestValue = 1.15;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      SalamRoot(
        overrides: [noDatabase],
        config: localConfig(8000),
        savedLanguage: AppLanguage.en,
        savedSession: savedSession(),
      ),
    );
    // The page holds animations that never end, so nothing "settles" there.
    Future<void> tap(Finder finder) async {
      await tester.tap(finder);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    await tap(find.text('Profile'));
    await tap(find.text('Components'));
    expect(find.byType(GalleryScreen), findsOneWidget);
    expect(find.text('115 %'), findsOneWidget, reason: 'Size of the phone.');

    await tap(find.widgetWithText(SalamSelectField, 'Language'));
    await tap(find.text('العربية'));
    final title = find.widgetWithText(AppBar, 'المكوّنات');
    expect(Directionality.of(tester.element(title)), TextDirection.rtl);

    await tap(find.widgetWithText(SalamSelectField, 'حجم النص'));
    await tap(find.text('200 %'));
    expect(MediaQuery.textScalerOf(tester.element(title)).scale(16), 32);
  });
}
