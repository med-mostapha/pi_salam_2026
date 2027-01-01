import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/reports/category.dart';
import 'package:salam/core/storage/token_store.dart';
import 'package:salam/features/auth/application/session_controller.dart';
import 'package:salam/features/auth/data/auth_repository.dart';
import 'package:salam/features/auth/data/session.dart';
import 'package:salam/features/drafts/application/drafts.dart';
import 'package:salam/features/drafts/data/saved_draft.dart';
import 'package:salam/features/reporting/application/categories.dart';
import 'package:salam/features/reporting/application/report_flow.dart';
import 'package:salam/features/reporting/data/photo_camera.dart';
import 'package:salam/features/reporting/data/photo_folder.dart';
import 'package:salam/features/reporting/data/report_draft.dart';
import 'package:salam/l10n/language.dart';

import '../../support/auth_data.dart';
import '../../support/fake_auth_repository.dart';
import '../../support/fake_drafts.dart';
import '../../support/fake_reporting.dart';
import '../../support/report_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeReporting fake;
  late ProviderContainer container;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    fake = FakeReporting();
    container = ProviderContainer(
      retry: neverRetry,
      overrides: [
        ...fake.overrides,
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        savedTokensProvider.overrideWithValue(savedSession().tokens),
        savedUserProvider.overrideWithValue(savedSession().user),
      ],
    );
    addTearDown(container.dispose);
    container.listen(reportFlowProvider, (_, _) {});
  });

  ReportFlow flow() => container.read(reportFlowProvider);
  ReportFlowController controller() =>
      container.read(reportFlowProvider.notifier);
  final pothole = Category.fromJson(categoryJson());
  const place = ReportPosition(LatLng(18.1, -15.9), accuracy: 12);

  /// Goes to the check of the reports nearby.
  Future<void> reachExisting() async {
    await controller().takePhoto();
    controller()
      ..acceptPhotos()
      ..chooseCategory(pothole);
    await controller().choosePosition(place);
  }

  group('photos', () {
    test('no step opens without a photo', () async {
      controller().acceptPhotos();
      expect(flow().step, ReportStep.capture);

      fake.takesPhoto = false;
      await controller().takePhoto();
      controller().acceptPhotos();
      expect(flow().step, ReportStep.capture);
      expect(flow().failure, isNull);
    });

    test('takes five at most, removes one, and replaces one', () async {
      for (var i = 0; i < 6; i++) {
        await controller().takePhoto();
      }
      expect(flow().draft.photos, hasLength(5));
      expect(fake.calls, hasLength(5), reason: 'The camera stays closed.');

      await controller().takePhoto(replaced: '/ready/2.jpg');
      await controller().removePhoto('/ready/4.jpg');
      expect(flow().draft.photos, [
        '/ready/1.jpg',
        '/ready/6.jpg',
        '/ready/3.jpg',
        '/ready/5.jpg',
      ]);
      expect(fake.files, flow().draft.photos.toSet());
    });

    test('two quick taps open the camera once', () async {
      fake.pause = Completer();
      final taps = [controller().takePhoto(), controller().takePhoto()];
      expect(flow().isPreparing, isTrue);
      fake.pause!.complete();
      await Future.wait(taps);

      expect(flow().draft.photos, hasLength(1));
      expect(flow().isPreparing, isFalse);
    });

    test('says when the camera or the photo fails', () async {
      fake.cameraFailure = const CameraFailure();
      await controller().takePhoto();
      expect(flow().failure, isA<CameraFailure>());

      fake
        ..cameraFailure = null
        ..photoFailure = const PhotoFailure();
      await controller().takePhoto();
      expect(flow().failure, isA<PhotoFailure>());
      expect(flow().isPreparing, isFalse);
    });

    test('a photo that comes after the user left is deleted', () async {
      fake.pause = Completer();
      final photo = controller().takePhoto();
      await controller().discard();
      fake.pause!.complete();
      await photo;

      expect(flow().draft.photos, isEmpty);
      expect(fake.files, isEmpty);
    });

    test('a photo leaves nothing behind when the app closes', () async {
      final photo = controller().takePhoto();
      container.dispose();
      await photo;

      expect(fake.files, isEmpty);
    });
  });

  group('a photo taken while the app was closed', () {
    test('starts a report', () async {
      fake
        ..files.add('/ready/old.jpg')
        ..lostPhoto = '/cache/lost.jpg';

      expect(await controller().recoverPhoto(), isTrue);
      expect(flow().draft.photos, ['/ready/lost.jpg']);
      expect(fake.files, {'/ready/lost.jpg'}, reason: 'No old photo stays.');
    });

    test('does nothing when there is none, or it is broken', () async {
      expect(await controller().recoverPhoto(), isFalse);

      fake
        ..lostPhoto = '/cache/lost.jpg'
        ..photoFailure = const PhotoFailure();
      expect(await controller().recoverPhoto(), isFalse);
      expect(flow().draft.photos, isEmpty);
      expect(flow().isPreparing, isFalse);
    });

    test('is not shown to someone who is signed out', () async {
      await container.read(sessionProvider.notifier).signOut();
      fake.lostPhoto = '/cache/lost.jpg';

      expect(await controller().recoverPhoto(), isFalse);
      expect(flow().draft.photos, isEmpty);
    });

    test('is left alone when the app closes meanwhile', () async {
      fake.lostPhoto = '/cache/lost.jpg';
      final recovery = controller().recoverPhoto();
      container.dispose();

      expect(await recovery, isFalse);
    });
  });

  group('existing reports', () {
    test('are looked for with the category and the radius', () async {
      fake.nearby = [nearbyJson()];
      await reachExisting();

      expect(fake.calls.last, 'nearby pothole 42');
      expect(flow().step, ReportStep.existing);
      expect(flow().found, hasLength(1));

      controller().skipExisting();
      expect(flow().step, ReportStep.submit);
      controller().goBack();
      expect(flow().step, ReportStep.existing);
    });

    test('without any, the step is skipped in both directions', () async {
      await reachExisting();
      expect(flow().step, ReportStep.submit);

      controller().goBack();
      expect(flow().step, ReportStep.location);
    });

    test('a failure stays on the step, and a retry goes on', () async {
      fake.nearbyFailure = const NetworkFailure();
      await reachExisting();
      expect(flow().step, ReportStep.existing);
      expect(flow().failure, isA<NetworkFailure>());

      fake.nearbyFailure = null;
      await controller().findExisting();
      expect(flow().step, ReportStep.submit);
      expect(flow().failure, isNull);
    });

    test('an answer that comes after Back is ignored', () async {
      await controller().takePhoto();
      controller()
        ..acceptPhotos()
        ..chooseCategory(pothole);
      fake.pause = Completer();
      final search = controller().choosePosition(place);
      controller().goBack();
      fake.pause!.complete();
      await search;

      expect(flow().step, ReportStep.location);
    });
  });

  group('confirmation', () {
    test('ends the flow, and can be taken back with nothing lost', () async {
      fake.nearby = [nearbyJson()];
      await reachExisting();
      await controller().confirm(flow().found!.single);

      expect(fake.calls.last, 'confirm report-1');
      expect(
        flow().end,
        isA<ReportConfirmed>().having((end) => end.isNew, 'isNew', isTrue),
      );

      await controller().undoConfirmation();
      expect(fake.calls, containsAllInOrder(['withdraw report-1']));
      expect(flow().end, isNull);
      expect(flow().step, ReportStep.existing);
      expect(flow().draft.photos, hasLength(1));
    });

    for (final report in [
      nearbyJson(isMine: true),
      nearbyJson(isConfirmedByMe: true),
    ]) {
      test('asks nothing when it is already known: '
          'mine ${report['is_mine']}', () async {
        fake.nearby = [report];
        await reachExisting();
        final calls = fake.calls.length;
        await controller().confirm(flow().found!.single);

        expect(fake.calls, hasLength(calls));
        expect(
          flow().end,
          isA<ReportConfirmed>().having((end) => end.isNew, 'isNew', isFalse),
        );
      });
    }

    for (final failure in [const ConflictFailure(), const NotFoundFailure()]) {
      test('$failure: looks again, and says why', () async {
        fake
          ..nearby = [nearbyJson(), nearbyJson(id: 'report-2')]
          ..confirmFailure = failure;
        await reachExisting();
        fake.nearby = [nearbyJson(id: 'report-2')];
        await controller().confirm(flow().found!.first);

        expect(flow().found!.single.id, 'report-2');
        expect(flow().failure, isA<ConflictFailure>());
        expect(flow().end, isNull);
      });
    }

    test('without a connection, the list stays', () async {
      fake
        ..nearby = [nearbyJson()]
        ..confirmFailure = const NetworkFailure();
      await reachExisting();
      await controller().confirm(flow().found!.single);

      expect(flow().failure, isA<NetworkFailure>());
      expect(flow().found, hasLength(1));
      expect(flow().busyReport, isNull);
    });
  });

  group('sending', () {
    test('ends with the receipt, and frees the photos', () async {
      await reachExisting();
      controller().changeDetails(
        landmark: 'Market',
        description: 'Hole',
        peopleInDanger: true,
      );
      await controller().send();

      final sent = fake.drafts.single;
      expect(sent.landmark, 'Market');
      expect(sent.description, 'Hole');
      expect(sent.peopleInDanger, isTrue);
      expect(sent.photos, hasLength(1));
      expect(flow().end, isA<ReportSent>());
      expect(fake.files, isEmpty);
    });

    for (final failure in [
      const NetworkFailure(),
      const TimeoutFailure(),
      const ServerFailure(503),
    ]) {
      test('$failure: the report waits in the queue', () async {
        await reachExisting();
        fake.sendFailure = failure;
        await controller().send();
        await pumpEventQueue();
        expect(flow().end, isA<ReportQueued>());

        final sent = fake.drafts.single;
        await controller().discard();
        await pumpEventQueue();
        final saved = fake.savedDrafts.drafts.values.single;
        expect(saved.state, DraftState.queued);
        expect(saved.isOpen, isFalse);
        expect(saved.content.toJson(), sent.toJson());
        expect(fake.files, sent.photos.toSet());
        expect(flow().draft.isEmpty, isTrue);
      });
    }

    test('two quick taps send once, and Back waits', () async {
      await reachExisting();
      fake.pause = Completer();
      final sending = [controller().send(), controller().send()];
      fake.progress!(0.5);
      fake.progress!(0.501);
      expect(flow().progress, 0.5);
      expect(controller().goBack(), isTrue);
      expect(flow().step, ReportStep.submit);

      fake.pause!.complete();
      await Future.wait(sending);
      expect(fake.drafts, hasLength(1));
    });

    test('can be stopped, and the draft stays', () async {
      await reachExisting();
      fake.pause = Completer();
      final sending = controller().send();
      controller().stopSending();
      await sending;

      expect(flow().isSending, isFalse);
      expect(flow().step, ReportStep.submit);
      expect(flow().draft.photos, hasLength(1));
      fake.pause!.complete();
    });
  });

  group('a refusal keeps the draft and goes to the right step', () {
    for (final (field, step) in [
      ('photos.1', ReportStep.capture),
      ('category', ReportStep.category),
      ('latitude', ReportStep.location),
      ('longitude', ReportStep.location),
      ('description', ReportStep.submit),
      ('address', ReportStep.submit),
      ('client_ref', ReportStep.submit),
    ]) {
      test(field, () async {
        await reachExisting();
        fake.sendFailure = InvalidRequestFailure({
          field: ['Refused.'],
        });
        await controller().send();

        expect(flow().step, step);
        expect(flow().failure, isA<InvalidRequestFailure>());
        expect(flow().draft.photos, hasLength(1));
        expect(flow().isSending, isFalse);
      });
    }

    test('a refused category is read again from the server', () async {
      container.listen(categoriesProvider, (_, _) {});
      await container.read(categoriesProvider.future);
      await reachExisting();
      fake.sendFailure = const InvalidRequestFailure({
        'category': ['Refused.'],
      });
      await controller().send();
      await container.read(categoriesProvider.future);

      expect(fake.calls.where((call) => call == 'categories'), hasLength(2));
    });

    test('too many reports: says until when', () async {
      final now = DateTime(2026, 12, 31, 12);
      await reachExisting();
      fake.sendFailure = const TooManyRequestsFailure(
        retryAfter: Duration(minutes: 3),
      );
      await withClock(Clock.fixed(now), () => controller().send());
      controller().changeDetails(description: 'Hole');

      expect(flow().waitUntil, now.add(const Duration(minutes: 3)));
    });

    test('a session that ends on the way is not an error here', () async {
      await reachExisting();
      fake.sendFailure = const UnauthorizedFailure();
      await controller().send();

      expect(flow().failure, isNull);
      expect(flow().step, ReportStep.submit);
    });
  });

  group('the draft belongs to one person', () {
    SessionController session() => container.read(sessionProvider.notifier);

    test('it waits for the same person after the session expired', () async {
      await controller().takePhoto();
      await container.read(tokenStoreProvider).expire();
      expect(flow().draft.photos, hasLength(1));

      await session().start(savedSession(), AppLanguage.en);
      expect(flow().draft.photos, hasLength(1));
    });

    test('another person does not see it', () async {
      await controller().takePhoto();
      await container.read(tokenStoreProvider).expire();
      await session().start(
        Session.fromJson(
          sessionJson(user: {...userJson(), 'id': 'someone-else'}),
        ),
        AppLanguage.en,
      );

      expect(flow().draft.photos, isEmpty);
      await pumpEventQueue();
      expect(await container.read(draftsProvider.future), isEmpty);
      final me = savedSession().user.id;
      expect(await fake.savedDrafts.read(me), hasLength(1));
      expect(fake.files, hasLength(1), reason: 'It waits for its owner.');
    });

    test('signing out deletes all of their drafts, and no others', () async {
      final me = savedSession().user.id;
      for (final (name, owner) in [('mine', me), ('theirs', 'someone-else')]) {
        final draft = savedDraft(name, state: DraftState.queued);
        await fake.savedDrafts.write(owner, draft);
        fake.files.addAll(draft.content.photos);
      }
      await controller().takePhoto();
      await session().signOut();
      await pumpEventQueue();

      expect(flow().draft.photos, isEmpty);
      expect(await fake.savedDrafts.read(me), isEmpty);
      expect(await fake.savedDrafts.read('someone-else'), hasLength(1));
      expect(fake.files, {'/ready/theirs.jpg'});
    });
  });

  group('the draft is kept on the phone', () {
    Future<SavedDraft> saved() async {
      await pumpEventQueue();
      return fake.savedDrafts.drafts.values.single;
    }

    test('after each step, until it is sent', () async {
      await controller().takePhoto();
      expect((await saved()).step, 'capture');
      controller()
        ..acceptPhotos()
        ..chooseCategory(pothole);
      expect((await saved()).step, 'location');
      await controller().choosePosition(place);
      controller().changeDetails(description: 'Hole');

      final last = await saved();
      expect(last.step, 'submit');
      expect(last.isOpen, isTrue);
      expect(last.content.toJson(), flow().draft.toJson());

      await controller().send();
      await pumpEventQueue();
      expect(fake.savedDrafts.drafts, isEmpty);
    });

    test('not without its only photo', () async {
      await controller().takePhoto();
      await controller().removePhoto('/ready/1.jpg');
      await pumpEventQueue();
      expect(fake.savedDrafts.drafts, isEmpty);
    });

    test('not after a confirmation, unless it is taken back', () async {
      fake.nearby = [nearbyJson()];
      await reachExisting();
      await controller().confirm(flow().found!.single);
      await pumpEventQueue();
      expect(fake.savedDrafts.drafts, isEmpty);

      await controller().undoConfirmation();
      expect((await saved()).step, 'existing');
    });

    test('and opens again where the user stopped', () async {
      await reachExisting();
      controller().changeDetails(description: 'Hole');
      final content = flow().draft.toJson();
      await controller().putAside();
      expect(flow().draft.isEmpty, isTrue);
      final draft = await saved();
      expect(draft.isOpen, isFalse);

      await controller().restore(draft);
      expect(flow().step, ReportStep.submit);
      expect(flow().draft.toJson(), content);
      expect((await saved()).isOpen, isTrue);
    });

    test('a draft whose photos are gone starts at the camera', () async {
      await reachExisting();
      controller().changeDetails(description: 'Hole');
      await controller().putAside();
      fake.files.clear();

      await controller().restore(await saved());
      expect(flow().step, ReportStep.capture);
      expect(flow().draft.description, 'Hole');
    });

    test('a refused draft opens on the page to change', () async {
      await reachExisting();
      await controller().putAside();
      final draft = (await saved()).copyWith(problems: ['category']);

      await controller().restore(draft);
      expect(flow().step, ReportStep.category);
      expect(flow().failure, isA<InvalidRequestFailure>());
    });

    test('the photo of a closed app joins the open draft', () async {
      await reachExisting();
      final draft = await saved();
      final next = ProviderContainer(
        retry: neverRetry,
        overrides: [
          ...fake.overrides,
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
          savedTokensProvider.overrideWithValue(savedSession().tokens),
          savedUserProvider.overrideWithValue(savedSession().user),
        ],
      );
      addTearDown(next.dispose);
      next.listen(reportFlowProvider, (_, _) {});
      fake
        ..files.add('/ready/orphan.jpg')
        ..lostPhoto = '/cache/lost.jpg';

      final restarted = next.read(reportFlowProvider.notifier);
      expect(await restarted.recoverPhoto(), isTrue);
      final open = next.read(reportFlowProvider).draft;
      expect(open.clientRef, draft.id);
      expect(open.photos, ['/ready/1.jpg', '/ready/lost.jpg']);
      expect(fake.files, {'/ready/1.jpg', '/ready/lost.jpg'});
    });

    test('a broken storage does not stop the report', () async {
      fake
        ..savedDrafts.isBroken = true
        ..files.add('/ready/old.jpg');
      expect(await controller().recoverPhoto(), isFalse);
      expect(fake.files, {'/ready/old.jpg'}, reason: 'It may be of a draft.');

      await reachExisting();
      await controller().send();
      expect(flow().end, isA<ReportSent>());
    });
  });
}
