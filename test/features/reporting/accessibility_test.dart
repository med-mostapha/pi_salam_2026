import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/app/router.dart';
import 'package:salam/app/salam_app.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/reports/category.dart';
import 'package:salam/features/nearby/data/nearby_report.dart';
import 'package:salam/features/reporting/application/report_flow.dart';
import 'package:salam/features/reporting/data/location_service.dart';
import 'package:salam/features/reporting/data/report_draft.dart';
import 'package:salam/features/reporting/data/report_repository.dart';
import 'package:salam/l10n/language.dart';

import '../../support/auth_data.dart';
import '../../support/fake_reporting.dart';
import '../../support/local_server.dart';
import '../../support/open_page.dart';
import '../../support/phone_view.dart';
import '../../support/report_data.dart';

/// Opens every page of the flow in every language on a small phone, with normal
/// and with very large text.
void main() {
  final draft = ReportDraft.empty().copyWith(
    photos: ['/ready/1.jpg', '/ready/2.jpg', '/ready/3.jpg'],
    category: Category.fromJson(categoryJson()),
    position: const ReportPosition(LatLng(18.1, -15.9), accuracy: 900),
    description: 'A deep hole',
  );
  final nearby = NearbyReport.fromJson(nearbyJson());
  ReportFlow at(
    ReportStep step, {
    FlowEnd? end,
    double? progress,
    Exception? failure,
  }) => ReportFlow(
    draft: draft,
    step: step,
    found: [
      nearby,
      NearbyReport.fromJson(
        nearbyJson(status: 'submitted', description: '', isMine: true),
      ),
    ],
    end: end,
    progress: progress,
    failure: failure,
  );
  InvalidRequestFailure refused(String field) => InvalidRequestFailure({
    field: ['x'],
  });

  final pages = {
    'capture': at(ReportStep.capture, failure: refused('photos')),
    'category': at(ReportStep.category, failure: refused('category')),
    'location': at(ReportStep.location, failure: refused('latitude')),
    'no location': ReportFlow(
      step: ReportStep.location,
      draft: ReportDraft.empty().copyWith(category: draft.category),
    ),
    'no map': at(ReportStep.location),
    'no map, no location': ReportFlow(
      step: ReportStep.location,
      draft: ReportDraft.empty().copyWith(category: draft.category),
    ),
    'submit, no map': at(ReportStep.submit),
    'existing': at(ReportStep.existing, failure: const ConflictFailure()),
    'existing, offline': ReportFlow(
      step: ReportStep.existing,
      draft: draft,
      failure: const NetworkFailure(),
    ),
    'submit': at(ReportStep.submit, failure: const NetworkFailure()),
    'sending': at(ReportStep.submit, progress: 0.4),
    'thanks': at(
      ReportStep.existing,
      end: ReportConfirmed(nearby, isNew: true),
      failure: const ConflictFailure(),
    ),
    'queued': at(ReportStep.submit, end: const ReportQueued()),
    'receipt': at(
      ReportStep.submit,
      end: ReportSent(
        SentReport.fromJson(sentJson(duplicateOf: 'report-1'), isNew: false),
      ),
    ),
  };

  Future<void> open(
    WidgetTester tester,
    AppLanguage language,
    ReportFlow flow,
    double textScale, {
    required MapImages map,
  }) async {
    usePhoneView(tester, const Size(320, 640), textScale: textScale);
    final fake = FakeReporting()
      ..mapImages = map
      ..locationFailure = const LocationFailure(LocationProblem.blocked);
    await tester.pumpWidget(
      SalamRoot(
        config: localConfig(8000),
        savedLanguage: language,
        savedSession: savedSession(),
        overrides: [
          ...fake.overrides,
          reportFlowProvider.overrideWithBuild((ref, _) => flow),
        ],
      ),
    );
    await openPage(tester, AppRoutes.newReport);
    // The images of the map have failed, and its message appears.
    await tester.pump();
    await tester.pump();
    expect(
      find.textContaining(RegExp('map cannot|carte ne peut|عرض الخريطة')),
      map == MapImages.fail ? findsWidgets : findsNothing,
    );
  }

  for (final MapEntry(key: name, value: flow) in pages.entries) {
    for (final language in AppLanguage.values) {
      for (final textScale in [1.0, 2.0]) {
        testWidgets('${language.name} $name, text × $textScale', (
          tester,
        ) async {
          await open(
            tester,
            language,
            flow,
            textScale,
            map: name.contains('no map') ? MapImages.fail : MapImages.load,
          );

          expect(tester.takeException(), isNull, reason: 'Nothing is cut.');
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          // As in the test of the other pages: no Arabic in the test font.
          if (language != AppLanguage.ar) {
            await expectLater(tester, meetsGuideline(textContrastGuideline));
          }

          // The page, and the message in place of the map. A text field, which
          // also scrolls, is not a direct part of them.
          for (final view
              in find.byType(SingleChildScrollView).evaluate().toList()) {
            final scrollable = find
                .descendant(
                  of: find.byWidget(view.widget),
                  matching: find.byType(Scrollable),
                )
                .first;
            final position = tester.state<ScrollableState>(scrollable).position;
            position.jumpTo(position.maxScrollExtent);
          }
          await tester.pump();
          expect(tester.takeException(), isNull);
          expectTextAboveAndroidButtons(tester);
        });
      }
    }
  }
}
