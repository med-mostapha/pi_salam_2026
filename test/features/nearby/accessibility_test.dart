import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/app/router.dart';
import 'package:salam/app/salam_app.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/features/nearby/presentation/nearby_card.dart';
import 'package:salam/features/reporting/data/location_service.dart';
import 'package:salam/l10n/language.dart';

import '../../support/auth_data.dart';
import '../../support/fake_my_reports.dart';
import '../../support/fake_reporting.dart';
import '../../support/local_server.dart';
import '../../support/open_page.dart';
import '../../support/phone_view.dart';
import '../../support/report_data.dart';

/// Opens Home, the map and a report nearby, in every state and language, on a
/// small phone, with normal and with very large text.
void main() {
  FakeReporting refused() =>
      FakeReporting()
        ..locationFailure = const LocationFailure(LocationProblem.blocked);
  FakeReporting offline() =>
      FakeReporting()..nearbyFailure = const NetworkFailure();
  FakeReporting full() => FakeReporting()
    ..nearby = [for (var i = 0; i < 50; i++) nearbyJson(id: '$i')]
    ..myReports = (FakeMyReports()
      ..open = [
        [myReport('1')],
      ]);
  FakeReporting one({bool isMine = false, bool isConfirmed = false}) =>
      FakeReporting()
        ..nearby = [
          nearbyJson(
            status: 'submitted',
            description: '',
            isMine: isMine,
            isConfirmedByMe: isConfirmed,
          ),
        ];

  final pages = <String, (String, FakeReporting Function())>{
    'home, empty': (AppRoutes.home, FakeReporting.new),
    'home, full': (AppRoutes.home, full),
    'home, no position': (AppRoutes.home, refused),
    'home, offline': (AppRoutes.home, offline),
    'map, full': (AppRoutes.map, full),
    'map, no position': (AppRoutes.map, refused),
    'map, offline': (AppRoutes.map, offline),
    'map, no images': (
      AppRoutes.map,
      () => refused()..mapImages = MapImages.fail,
    ),
    'map, as a list': (AppRoutes.map, full),
    'sheet': (AppRoutes.home, one),
    'sheet, mine': (AppRoutes.home, () => one(isMine: true)),
    'sheet, confirmed': (AppRoutes.home, () => one(isConfirmed: true)),
  };

  for (final MapEntry(key: name, value: (route, phone)) in pages.entries) {
    for (final language in AppLanguage.values) {
      for (final textScale in [1.0, 2.0]) {
        testWidgets('${language.name} $name, text × $textScale', (
          tester,
        ) async {
          usePhoneView(tester, const Size(320, 640), textScale: textScale);
          await tester.pumpWidget(
            SalamRoot(
              config: localConfig(8000),
              savedLanguage: language,
              savedSession: savedSession(),
              overrides: phone().overrides,
            ),
          );
          await openPage(tester, route);
          for (var i = 0; i < 3; i++) {
            await tester.pump();
          }
          if (name == 'map, as a list') {
            await tester.tap(find.byIcon(Icons.list));
            await tester.pump();
          }
          if (name.startsWith('sheet')) {
            await tester.scrollUntilVisible(find.byType(NearbyCard), 200);
            await tester.tap(find.byType(NearbyCard));
            await tester.pump();
            await tester.pump(const Duration(seconds: 1));
          }

          Future<void> check() async {
            expect(tester.takeException(), isNull, reason: 'Nothing is cut.');
            await expectLater(
              tester,
              meetsGuideline(androidTapTargetGuideline),
            );
            await expectLater(
              tester,
              meetsGuideline(labeledTapTargetGuideline),
            );
            // As in the test of the other pages: no Arabic in the test font.
            if (language != AppLanguage.ar) {
              await expectLater(tester, meetsGuideline(textContrastGuideline));
            }
          }

          await check();
          for (final element
              in find.byType(Scrollable).hitTestable().evaluate().toList()) {
            final position =
                ((element as StatefulElement).state as ScrollableState)
                    .position;
            if (position.axis == Axis.vertical) {
              position.jumpTo(position.maxScrollExtent);
            }
          }
          await tester.pump();
          await check();
          // Behind a sheet, the page itself may go below the buttons.
          if (!name.startsWith('sheet')) expectTextAboveAndroidButtons(tester);
        });
      }
    }
  }
}
