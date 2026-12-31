import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/features/auth/application/session_controller.dart';
import 'package:salam/features/my_reports/application/my_reports.dart';
import 'package:salam/features/my_reports/application/report_detail.dart';
import 'package:salam/features/my_reports/data/my_reports_repository.dart';

import '../../support/auth_data.dart';
import '../../support/fake_my_reports.dart';
import '../../support/fake_reporting.dart';

void main() {
  late FakeMyReports fake;
  late ProviderContainer container;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    fake = FakeMyReports()
      ..open = [
        [myReport('1'), myReport('2')],
        [myReport('2'), myReport('3')],
      ];
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        ...FakeReporting().overrides,
        myReportsRepositoryProvider.overrideWithValue(fake),
        sessionProvider.overrideWithBuild(
          (ref, _) => SignedIn(savedSession().user),
        ),
      ],
    );
    addTearDown(container.dispose);
  });

  final provider = myReportsProvider(true);
  MyReports controller() => container.read(provider.notifier);
  MyReportsList list() => container.read(provider).requireValue;
  List<String> ids() => [for (final report in list().reports) report.id];

  test('adds the next page, without the report that comes twice', () async {
    await container.read(provider.future);
    expect(ids(), ['1', '2']);
    expect(list().hasMore, isTrue);

    await controller().readMore();
    expect(ids(), ['1', '2', '3']);
    expect(list().hasMore, isFalse);

    await controller().readMore();
    expect(fake.calls, ['open 1', 'open 2']);
  });

  test('asks for the next page only once at a time', () async {
    await container.read(provider.future);
    await Future.wait([controller().readMore(), controller().readMore()]);

    expect(fake.calls, ['open 1', 'open 2']);
  });

  test(
    'a failure keeps the reports, and the page can be asked again',
    () async {
      await container.read(provider.future);
      fake.failure = const NetworkFailure();
      await controller().readMore();
      expect(ids(), ['1', '2']);
      expect(list().moreFailure, isA<NetworkFailure>());

      fake.failure = null;
      await controller().readMore();
      expect(ids(), ['1', '2', '3']);
      expect(list().moreFailure, isNull);
    },
  );

  test('a page that no longer exists is the end', () async {
    await container.read(provider.future);
    fake.failure = const NotFoundFailure();
    await controller().readMore();

    expect(list().hasMore, isFalse);
    expect(list().moreFailure, isNull);
  });

  test('a page that comes after a refresh is dropped', () async {
    await container.read(provider.future);
    fake.pause = Completer();
    final more = controller().readMore();
    final pause = fake.pause!;
    fake
      ..pause = null
      ..open = [
        [myReport('9')],
      ];
    await container.refresh(provider.future);
    pause.complete();
    await more;

    expect(ids(), ['9']);
  });

  test('reads the list again when a report has changed', () async {
    container.listen(provider, (_, _) {});
    await container.read(provider.future);
    container.read(latestReportProvider.notifier).announce(myReport('1'));
    await container.read(provider.future);
    expect(fake.calls, hasLength(1));

    container
        .read(latestReportProvider.notifier)
        .announce(myReport('1', status: 'verified'));
    await container.read(provider.future);
    expect(fake.calls, hasLength(2));
  });
}
