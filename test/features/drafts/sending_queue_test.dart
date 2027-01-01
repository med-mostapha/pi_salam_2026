import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/storage/token_store.dart';
import 'package:salam/features/auth/application/session_controller.dart';
import 'package:salam/features/auth/data/auth_repository.dart';
import 'package:salam/features/drafts/application/drafts.dart';
import 'package:salam/features/drafts/application/sending_queue.dart';
import 'package:salam/features/drafts/data/saved_draft.dart';
import 'package:salam/l10n/language.dart';

import '../../support/auth_data.dart';
import '../../support/fake_auth_repository.dart';
import '../../support/fake_drafts.dart';
import '../../support/fake_reporting.dart';

/// Each test has the clock of a widget test, so that long delays take no time.
void main() {
  late FakeReporting fake;
  final me = savedSession().user.id;
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    fake = FakeReporting();
  });

  SavedDraft add(String name, {String? owner, int day = 1}) {
    final draft = savedDraft(name, state: DraftState.queued, day: day);
    fake.savedDrafts.drafts[draft.id] = draft;
    fake.savedDrafts.owners[draft.id] = owner ?? me;
    fake.files.addAll(draft.content.photos);
    return draft;
  }

  /// Opens the app. The caller closes it with `dispose`.
  Future<ProviderContainer> start(WidgetTester tester) async {
    final container = ProviderContainer(
      retry: neverRetry,
      overrides: [
        ...fake.overrides,
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        savedTokensProvider.overrideWithValue(savedSession().tokens),
        savedUserProvider.overrideWithValue(savedSession().user),
      ],
    );
    container.listen(sendingQueueProvider, (_, _) {});
    await tester.pump();
    await tester.pump();
    return container;
  }

  List<String> sent() => [for (final draft in fake.drafts) draft.description];
  List<SavedDraft> left() => fake.savedDrafts.drafts.values.toList();

  testWidgets('sends what waits at the start, the oldest first', (
    tester,
  ) async {
    add('second', day: 2);
    add('first');
    add('of someone else', owner: 'other');
    final app = await start(tester);

    expect(sent(), ['first', 'second']);
    expect(left().single.content.description, 'of someone else');
    expect(fake.files, {'/ready/of someone else.jpg'});
    expect(app.read(sendingQueueProvider).sent, isNotNull);
    expect(app.read(draftsProvider).value, isEmpty);
    app.dispose();
  });

  testWidgets('waits longer after each failure, with the same reference', (
    tester,
  ) async {
    final draft = add('one');
    fake.sendFailure = const NetworkFailure();
    final app = await start(tester);
    expect(fake.drafts, hasLength(1));

    var tries = 1;
    for (final delay in [...SendingQueue.delays, SendingQueue.delays.last]) {
      await tester.pump(delay - const Duration(seconds: 1));
      expect(fake.drafts, hasLength(tries), reason: 'Before $delay.');
      await tester.pump(const Duration(seconds: 1));
      expect(fake.drafts, hasLength(++tries), reason: 'After $delay.');
    }
    fake.sendFailure = null;
    await tester.pump(SendingQueue.delays.last);
    expect({for (final try_ in fake.drafts) try_.clientRef}, {draft.id});
    expect(left(), isEmpty);

    final count = fake.drafts.length;
    await tester.pump(const Duration(hours: 1));
    expect(fake.drafts, hasLength(count), reason: 'It arrived.');
    app.dispose();
  });

  testWidgets('obeys the time that the server asks for', (tester) async {
    add('one');
    add('two', day: 2);
    fake.sendFailure = const TooManyRequestsFailure(
      retryAfter: Duration(minutes: 20),
    );
    final app = await start(tester);
    fake.sendFailure = null;
    await tester.pump(const Duration(minutes: 19));
    expect(sent(), ['one']);
    await tester.pump(const Duration(minutes: 1));
    expect(sent(), ['one', 'one', 'two']);
    app.dispose();
  });

  testWidgets('a refused report asks for a change and is not sent again', (
    tester,
  ) async {
    add('one');
    fake.sendFailure = const InvalidRequestFailure({
      'category': ['Refused.'],
    });
    final app = await start(tester);
    await tester.pump(const Duration(hours: 1));

    expect(fake.drafts, hasLength(1));
    expect(left().single.state, DraftState.attention);
    expect(left().single.problems, ['category']);
    expect(fake.files, hasLength(1));
    app.dispose();
  });

  testWidgets('a report that breaks the server does not stop the others', (
    tester,
  ) async {
    add('one');
    add('two', day: 2);
    fake.sendFailure = const ServerFailure(500);
    final app = await start(tester);
    expect(sent(), ['one', 'two']);
    expect(left(), hasLength(2));
    app.dispose();
  });

  testWidgets('sends one at a time, also when asked twice', (tester) async {
    add('one');
    add('two', day: 2);
    fake.pause = Completer();
    final app = await start(tester);
    unawaited(app.read(sendingQueueProvider.notifier).run());
    await tester.pump();
    expect(sent(), ['one']);
    expect(
      app.read(sendingQueueProvider).current,
      fake.drafts.single.clientRef,
    );

    fake.pause!.complete();
    await tester.pump();
    await tester.pump();
    expect(sent(), ['one', 'two']);
    app.dispose();
  });

  testWidgets('stops when the session ends, and goes on after the next one', (
    tester,
  ) async {
    add('one');
    fake.pause = Completer();
    final app = await start(tester);
    await app.read(tokenStoreProvider).expire();
    await tester.pump();
    await tester.pump(const Duration(hours: 1));
    expect(fake.drafts, hasLength(1));
    expect(left().single.state, DraftState.queued);

    fake.pause = null;
    await app
        .read(sessionProvider.notifier)
        .start(savedSession(), AppLanguage.en);
    // Well before the first delay: the sign-in itself starts it.
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 1));
    expect(sent(), ['one', 'one']);
    expect(left(), isEmpty);
    app.dispose();
  });

  testWidgets('a draft that is not finished never leaves', (tester) async {
    final draft = savedDraft('draft');
    await fake.savedDrafts.write(me, draft);
    await fake.savedDrafts.write(
      me,
      savedDraft('open', state: DraftState.queued).copyWith(isOpen: true),
    );
    final app = await start(tester);
    await tester.pump(const Duration(hours: 1));
    expect(fake.drafts, isEmpty);
    app.dispose();
  });

  testWidgets('tries again as soon as the network is back', (tester) async {
    add('one');
    fake.sendFailure = const NetworkFailure();
    final app = await start(tester);
    fake.network.add(false);
    await tester.pump();
    fake.sendFailure = null;
    fake.network.add(true);
    await tester.pump(const Duration(milliseconds: 1));
    expect(sent(), ['one', 'one']);
    expect(left(), isEmpty);
    app.dispose();
  });
}
