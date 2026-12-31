import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:salam/core/reports/category.dart';
import 'package:salam/features/reporting/data/report_draft.dart';

import '../../../support/report_data.dart';

void main() {
  ReportDraft fullDraft() => ReportDraft.empty().copyWith(
    photos: ['/photos/1.jpg', '/photos/2.jpg'],
    category: Category.fromJson(categoryJson()),
    position: const ReportPosition(LatLng(18.0866, -15.975), accuracy: 12.5),
    landmark: 'Near the market',
    description: 'حفرة كبيرة',
    peopleInDanger: true,
  );

  test('keeps the same reference through every change', () {
    final draft = ReportDraft.empty();

    expect(draft.clientRef, matches(RegExp(r'^[0-9a-f-]{36}$')));
    expect(draft.copyWith(description: 'Hole').clientRef, draft.clientRef);
    expect(ReportDraft.empty().clientRef, isNot(draft.clientRef));
  });

  for (final (name, draft) in [
    ('empty', ReportDraft.empty()),
    ('full', fullDraft()),
  ]) {
    test('an $name draft can be saved and read again', () {
      final saved = jsonEncode(draft.toJson());
      final read = ReportDraft.fromJson(jsonDecode(saved));

      expect(jsonEncode(read.toJson()), saved);
    });
  }

  test('a damaged copy is refused', () {
    final json = fullDraft().toJson();

    for (final key in json.keys) {
      expect(
        () => ReportDraft.fromJson({...json}..remove(key)),
        throwsFormatException,
        reason: key,
      );
    }
    expect(
      () => ReportDraft.fromJson({
        ...json,
        'photos': [1],
      }),
      throwsFormatException,
    );
  });

  test('is empty until there is something to lose', () {
    final draft = ReportDraft.empty();

    expect(draft.isEmpty, isTrue);
    expect(draft.copyWith(photos: ['1.jpg']).isEmpty, isFalse);
    expect(draft.copyWith(description: 'Hole').isEmpty, isFalse);
  });
}
