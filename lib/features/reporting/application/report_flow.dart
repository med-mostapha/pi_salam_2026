import 'dart:async';

import 'package:clock/clock.dart';
import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/reports/category.dart';
import 'package:salam/features/auth/application/session_controller.dart';
import 'package:salam/features/auth/data/user.dart';
import 'package:salam/features/drafts/application/drafts.dart';
import 'package:salam/features/drafts/data/saved_draft.dart';
import 'package:salam/features/nearby/data/nearby_report.dart';
import 'package:salam/features/nearby/data/nearby_repository.dart';
import 'package:salam/features/reporting/application/categories.dart';
import 'package:salam/features/reporting/data/photo_camera.dart';
import 'package:salam/features/reporting/data/photo_folder.dart';
import 'package:salam/features/reporting/data/report_draft.dart';
import 'package:salam/features/reporting/data/report_repository.dart';

/// The pages of the flow, in order. The user counts four steps: the category
/// belongs to the first one.
enum ReportStep {
  capture(1),
  category(1),
  location(2),
  existing(3),
  submit(4);

  const ReportStep(this.number);

  static const count = 4;

  final int number;
}

/// How the flow ended.
sealed class FlowEnd {
  const FlowEnd();
}

final class ReportSent extends FlowEnd {
  const ReportSent(this.report);

  final SentReport report;
}

/// The server could not be reached. The report leaves later by itself.
final class ReportQueued extends FlowEnd {
  const ReportQueued();
}

/// The problem was already reported, so nothing was sent.
final class ReportConfirmed extends FlowEnd {
  const ReportConfirmed(this.report, {required this.isNew});

  final NearbyReport report;

  /// False when it was the user's own report, or confirmed before.
  final bool isNew;
}

/// Where the user is in the flow.
class ReportFlow {
  const ReportFlow({
    required this.draft,
    this.step = ReportStep.capture,
    this.found,
    this.end,
    this.isPreparing = false,
    this.busyReport,
    this.progress,
    this.failure,
    this.waitUntil,
  });

  final ReportDraft draft;
  final ReportStep step;

  /// The reports of the same problem nearby, or null when nobody looked yet.
  final List<NearbyReport>? found;
  final FlowEnd? end;

  /// Whether a photo is being taken or made ready.
  final bool isPreparing;

  /// The report that is being confirmed, or whose confirmation is taken back.
  final String? busyReport;

  /// How much is sent, from 0 to 1. Null when nothing is being sent.
  final double? progress;

  /// Why the last action failed: an [ApiFailure], a [CameraFailure] or a
  /// [PhotoFailure].
  final Exception? failure;

  /// When the server accepts a report again, after too many of them.
  final DateTime? waitUntil;

  bool get isSending => progress != null;

  /// A new state after an action. What was only true during the last action
  /// disappears unless it is given again.
  ReportFlow next({
    ReportDraft? draft,
    ReportStep? step,
    bool isPreparing = false,
    String? busyReport,
    double? progress,
    Exception? failure,
    DateTime? waitUntil,
  }) => ReportFlow(
    draft: draft ?? this.draft,
    step: step ?? this.step,
    found: found,
    end: end,
    isPreparing: isPreparing,
    busyReport: busyReport,
    progress: progress,
    failure: failure,
    waitUntil: waitUntil ?? this.waitUntil,
  );

  ReportFlow withFound(List<NearbyReport>? found) => ReportFlow(
    draft: draft,
    step: step,
    found: found,
    failure: failure,
    waitUntil: waitUntil,
  );

  ReportFlow withEnd(FlowEnd? end) => ReportFlow(
    draft: draft,
    step: step,
    found: found,
    end: end,
    waitUntil: waitUntil,
  );
}

final reportFlowProvider = NotifierProvider<ReportFlowController, ReportFlow>(
  ReportFlowController.new,
);

/// Leads from the first photo to the receipt.
///
/// It outlives its pages: when the session expires on the way, the user finds
/// the same draft after signing in again. Each change is also saved, so that
/// nothing is lost when the app closes.
class ReportFlowController extends Notifier<ReportFlow> {
  /// Whose draft it is.
  String? _owner;

  /// Changes with each search, so that an old answer is ignored.
  var _search = 0;
  CancelToken? _sending;

  PhotoFolder get _folder => ref.read(photoFolderProvider);
  Drafts get _drafts => ref.read(draftsProvider.notifier);
  NearbyRepository get _nearby => ref.read(nearbyRepositoryProvider);

  @override
  ReportFlow build() {
    if (ref.read(sessionProvider) case SignedIn(:final user)) _owner = user.id;
    ref.listen(sessionProvider, (_, session) {
      final owner = switch (session) {
        SignedIn(:final user) => user.id,
        SignedOut(hasExpired: true) => _owner,
        SignedOut() => null,
      };
      if (owner == _owner) return;
      final former = _owner;
      // Only a sign-out deletes: another person just does not see the drafts.
      unawaited(owner == null && former != null ? _forget(former) : putAside());
      _owner = owner;
    });
    listenSelf(_save);
    return ReportFlow(draft: ReportDraft.empty());
  }

  /// Saves what has changed since [before].
  void _save(ReportFlow? before, ReportFlow flow) {
    final isKnown =
        before != null &&
        identical(before.draft, flow.draft) &&
        before.step == flow.step &&
        before.end == flow.end;
    if (isKnown) return;
    if (flow.end is ReportQueued) {
      unawaited(_write(flow, isOpen: false, as: DraftState.queued));
    } else if (flow.end != null) {
      // Nothing is left to do. Taking a confirmation back saves it again.
      unawaited(_drafts.remove(flow.draft.clientRef));
    } else if (!flow.draft.isEmpty) {
      unawaited(_write(flow, isOpen: true));
    } else if (before?.draft.clientRef == flow.draft.clientRef) {
      // The user has just removed the only photo.
      unawaited(_drafts.remove(flow.draft.clientRef));
    }
  }

  Future<void> _write(
    ReportFlow flow, {
    required bool isOpen,
    DraftState as = DraftState.draft,
  }) async {
    final owner = _owner;
    if (owner == null) return;
    await _drafts.save(
      owner,
      SavedDraft(
        content: flow.draft,
        step: flow.step.name,
        createdAt: clock.now(),
        isOpen: isOpen,
        state: as,
      ),
    );
  }

  /// Opens the camera, for one more photo or instead of [replaced].
  Future<void> takePhoto({String? replaced}) async {
    final isFull = state.draft.photos.length >= ReportDraft.maxPhotos;
    if (state.isPreparing || (isFull && replaced == null)) return;
    final draft = state.draft.clientRef;
    // The app can close during a wait, and `ref` is then of no use.
    final folder = _folder;
    state = state.next(isPreparing: true);

    String? photo;
    Exception? failure;
    try {
      final source = await ref.read(photoCameraProvider).take();
      if (source != null) photo = await folder.prepare(source);
    } on CameraFailure catch (error) {
      failure = error;
    } on PhotoFailure catch (error) {
      failure = error;
    }
    if (!_isStill(draft)) return folder.delete([?photo]);
    if (photo == null) {
      state = state.next(failure: failure);
      return;
    }
    final photos = [...state.draft.photos];
    final place = replaced == null ? -1 : photos.indexOf(replaced);
    if (place < 0) {
      photos.add(photo);
    } else {
      photos[place] = photo;
    }
    state = state.next(draft: state.draft.copyWith(photos: photos));
    if (place >= 0) await folder.delete([replaced!]);
  }

  /// Goes on with the photo that the last run of the app did not receive, in the
  /// draft that was open. False when there is none. Call it once, at the start.
  Future<bool> recoverPhoto() async {
    final folder = _folder;
    final camera = ref.read(photoCameraProvider);
    final drafts = _drafts;
    final owner = _owner;
    // The others were left by a run that stopped too early.
    final photos = await drafts.readPhotos();
    if (photos != null) await folder.keepOnly(photos);
    final source = await camera.recover();
    if (!ref.mounted) return false;
    final open = owner == null ? null : await drafts.takeOpen(owner);
    if (source == null || !ref.mounted) return false;
    final isCitizen = switch (ref.read(sessionProvider)) {
      SignedIn(:final user) => user.role == UserRole.citizen,
      SignedOut() => false,
    };
    if (!isCitizen || !state.draft.isEmpty || state.isPreparing) {
      await folder.delete([source]);
      return false;
    }

    final hasPlace =
        open != null && open.content.photos.length < ReportDraft.maxPhotos;
    state = hasPlace
        ? ReportFlow(draft: open.content, isPreparing: true)
        : state.next(isPreparing: true);
    final draft = state.draft.clientRef;
    String? photo;
    try {
      photo = await folder.prepare(source);
    } on PhotoFailure {
      // The user has to take it again.
    }
    if (!_isStill(draft)) {
      await folder.delete([?photo]);
      return false;
    }
    if (photo == null) {
      state = state.next();
      await putAside();
      return false;
    }
    state = state.next(
      draft: state.draft.copyWith(photos: [...state.draft.photos, photo]),
    );
    return true;
  }

  Future<void> removePhoto(String photo) async {
    if (state.isPreparing) return;
    final photos = state.draft.photos.where((other) => other != photo).toList();
    state = state.next(draft: state.draft.copyWith(photos: photos));
    await _folder.delete([photo]);
  }

  /// Goes on once there is a photo.
  void acceptPhotos() {
    if (state.isPreparing || state.draft.photos.isEmpty) return;
    state = state.next(step: ReportStep.category);
  }

  void chooseCategory(Category category) => state = state.next(
    draft: state.draft.copyWith(category: category),
    step: ReportStep.location,
  );

  /// Keeps the place, then looks for the same problem around it.
  Future<void> choosePosition(ReportPosition position) {
    state = state.next(draft: state.draft.copyWith(position: position));
    return findExisting();
  }

  /// Looks for the same problem nearby. Without any, it goes on to the last
  /// step by itself. [because] stays on the page, to explain a second search.
  Future<void> findExisting({ApiFailure? because}) async {
    final search = ++_search;
    final ReportDraft(:category!, :position!) = state.draft;
    state = state.withEnd(null).withFound(null).next(step: ReportStep.existing);
    try {
      final found = await _nearby.find(
        around: position.point,
        radius: searchRadius(
          duplicateRadius: category.duplicateRadius,
          accuracy: position.accuracy,
        ),
        category: category.code,
      );
      if (search != _search) return;
      state = state.withFound(found);
      state = found.isEmpty
          ? state.next(step: ReportStep.submit)
          : state.next(failure: because);
    } on ApiFailure catch (failure) {
      if (search == _search) state = state.next(failure: failure);
    }
  }

  /// "It is this one": says that the user has the same problem.
  Future<void> confirm(NearbyReport report) async {
    if (state.busyReport != null) return;
    if (report.isMine || report.isConfirmedByMe) {
      state = state.withEnd(ReportConfirmed(report, isNew: false));
      return;
    }
    final draft = state.draft.clientRef;
    state = state.next(busyReport: report.id);
    try {
      await _nearby.confirm(report.id);
      if (!_isStill(draft)) return;
      state = state.withEnd(ReportConfirmed(report, isNew: true));
    } on ApiFailure catch (failure) {
      if (!_isStill(draft)) return;
      if (failure is ConflictFailure || failure is NotFoundFailure) {
        await findExisting(because: const ConflictFailure());
      } else {
        state = state.next(failure: failure);
      }
    }
  }

  /// Takes the confirmation back, and returns to the reports nearby.
  Future<void> undoConfirmation() async {
    final end = state.end;
    if (end is! ReportConfirmed || state.busyReport != null) return;
    final draft = state.draft.clientRef;
    state = state.next(busyReport: end.report.id);
    try {
      await _nearby.withdraw(end.report.id);
      if (_isStill(draft)) await findExisting();
    } on ApiFailure catch (failure) {
      if (_isStill(draft)) state = state.next(failure: failure);
    }
  }

  /// "Mine is different".
  void skipExisting() => state = state.next(step: ReportStep.submit);

  void changeDetails({
    String? landmark,
    String? description,
    bool? peopleInDanger,
  }) => state = state.next(
    draft: state.draft.copyWith(
      landmark: landmark,
      description: description,
      peopleInDanger: peopleInDanger,
    ),
  );

  /// Sends the report, or leaves it to the queue when the server cannot be
  /// reached. Sending it again never makes a second report.
  Future<void> send() async {
    if (state.isSending) return;
    final draft = state.draft;
    final cancel = _sending = CancelToken();
    state = state.next(progress: 0);
    try {
      final report = await ref
          .read(reportRepositoryProvider)
          .send(
            draft,
            cancel: cancel,
            onProgress: (part) {
              // Each percent once is enough for the page.
              final isNews =
                  ((state.progress ?? 0) * 100).floor() < (part * 100).floor();
              if (_isStill(draft.clientRef) && state.isSending && isNews) {
                state = state.next(progress: part);
              }
            },
          );
      if (!_isStill(draft.clientRef)) return;
      final folder = _folder;
      state = state.withEnd(ReportSent(report));
      await folder.delete(draft.photos);
    } on ApiFailure catch (failure) {
      if (_isStill(draft.clientRef)) _handleRefusal(failure);
    }
  }

  /// Keeps the draft, and goes to the step that can solve the problem.
  void _handleRefusal(ApiFailure failure) {
    switch (failure) {
      // The user stopped it, or has to sign in again. Both know why.
      case CancelledFailure() || UnauthorizedFailure():
        state = state.next();
      case TooManyRequestsFailure(:final retryAfter?):
        state = state.next(waitUntil: clock.now().add(retryAfter));
      case InvalidRequestFailure():
        // Someone may have just disabled the category.
        if (failure.concerns('category')) ref.invalidate(categoriesProvider);
        state = state.next(failure: failure, step: _stepFor(failure));
      case NetworkFailure() || TimeoutFailure() || ServerFailure():
        state = state.withEnd(const ReportQueued());
      default:
        state = state.next(failure: failure);
    }
  }

  /// The page that can solve what the server refused.
  static ReportStep _stepFor(InvalidRequestFailure failure) =>
      failure.concerns('photos')
      ? ReportStep.capture
      : failure.concerns('category')
      ? ReportStep.category
      : failure.concerns('latitude') || failure.concerns('longitude')
      ? ReportStep.location
      : ReportStep.submit;

  void stopSending() => _sending?.cancel();

  /// Goes to the page before. False when there is none.
  bool goBack() {
    if (state.step == ReportStep.capture || state.end != null) return false;
    if (state.isSending) return true;
    _search++;
    final hasFound = state.found?.isNotEmpty ?? false;
    state = state.next(
      step: switch (state.step) {
        ReportStep.capture || ReportStep.category => ReportStep.capture,
        ReportStep.location => ReportStep.category,
        ReportStep.existing => ReportStep.location,
        ReportStep.submit =>
          hasFound ? ReportStep.existing : ReportStep.location,
      },
    );
    return true;
  }

  /// Opens a saved draft where the user stopped.
  Future<void> restore(SavedDraft saved) async {
    if (state.draft.clientRef == saved.id) return;
    await putAside();
    final photos = await _folder.existing(saved.content.photos);
    if (!ref.mounted) return;
    final draft = saved.content.copyWith(photos: photos);
    final problems = InvalidRequestFailure({
      for (final field in saved.problems) field: const [],
    });
    var step = ReportStep.values.asNameMap()[saved.step] ?? ReportStep.capture;
    if (saved.problems.isNotEmpty) step = _stepFor(problems);
    // A page needs what the pages before it gave.
    final last = photos.isEmpty
        ? ReportStep.capture
        : draft.category == null
        ? ReportStep.category
        : draft.position == null
        ? ReportStep.location
        : ReportStep.submit;
    if (step.index > last.index) step = last;

    state = ReportFlow(
      draft: draft,
      step: step,
      failure: saved.problems.isEmpty ? null : problems,
    );
    if (step == ReportStep.existing) unawaited(findExisting());
  }

  /// Keeps the draft for later, and gets ready for the next report.
  Future<void> putAside() async {
    if (!ref.mounted) return;
    final flow = state;
    _reset();
    if (flow.end == null && !flow.draft.isEmpty) {
      await _write(flow, isOpen: false);
    }
  }

  /// Forgets a saved draft and its photos.
  Future<void> delete(SavedDraft saved) async {
    if (state.draft.clientRef == saved.id) return discard();
    final folder = _folder;
    await _drafts.remove(saved.id);
    await folder.delete(saved.content.photos);
  }

  /// Leaves nothing of [owner] on the phone.
  Future<void> _forget(String owner) async {
    final drafts = _drafts;
    final folder = _folder;
    final current = state.draft.photos;
    _reset();
    await folder.delete([...current, ...await drafts.removeAll(owner)]);
  }

  void _reset() {
    _search++;
    _sending?.cancel();
    state = ReportFlow(draft: ReportDraft.empty());
  }

  /// Forgets the draft and its photos, and gets ready for the next report.
  /// A report that waits to be sent is no longer a part of this flow.
  Future<void> discard() async {
    if (!ref.mounted) return;
    if (state.end is ReportQueued) return _reset();
    final draft = state.draft;
    final folder = _folder;
    _reset();
    await _drafts.remove(draft.clientRef);
    await folder.delete(draft.photos);
  }

  /// Whether the user still works on the same draft after a wait.
  bool _isStill(String draft) => ref.mounted && state.draft.clientRef == draft;
}
