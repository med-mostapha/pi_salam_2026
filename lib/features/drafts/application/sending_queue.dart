import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/network/network_status.dart';
import 'package:salam/features/auth/application/session_controller.dart';
import 'package:salam/features/drafts/application/drafts.dart';
import 'package:salam/features/drafts/data/saved_draft.dart';
import 'package:salam/features/reporting/data/photo_folder.dart';
import 'package:salam/features/reporting/data/report_repository.dart';

/// What the queue is doing.
class Sending {
  const Sending({this.current, this.sent});

  /// The draft that is on its way. Nobody may change it now.
  final String? current;

  /// The last report that arrived.
  final SentReport? sent;
}

/// Sends the finished reports that could not leave earlier, one at a time,
/// while the app is open.
///
/// A report can arrive without its answer coming back. Each try has the same
/// reference, so the server still keeps only one.
class SendingQueue extends Notifier<Sending> {
  /// How long to wait after each failure. The last one repeats.
  static const delays = [
    Duration(seconds: 10),
    Duration(seconds: 30),
    Duration(minutes: 1),
    Duration(minutes: 2),
    Duration(minutes: 5),
  ];

  var _stop = CancelToken();
  Timer? _timer;
  var _isBusy = false;
  var _failures = 0;

  @override
  Sending build() {
    final stop = _stop = CancelToken();
    _isBusy = false;
    _failures = 0;
    ref
      ..listen(networkStatusProvider, (_, hasNetwork) {
        if (hasNetwork) unawaited(run());
      })
      ..onDispose(() {
        _timer?.cancel();
        _timer = null;
        stop.cancel();
      })
      ..listen(draftsProvider, (_, drafts) {
        // A new one has just failed: it waits like the others.
        final isWaiting = _isBusy || _timer != null;
        if (!isWaiting && _next(const {}) != null) _wait(_delay);
      });
    if (ref.watch(citizenIdProvider) != null) Future.microtask(run);
    return const Sending();
  }

  Duration get _delay => delays[min(_failures, delays.length - 1)];

  void _wait(Duration delay) => _timer = Timer(delay, run);

  /// The oldest draft that is ready and not in [tried].
  SavedDraft? _next(Set<String> tried) => ref
      .read(draftsProvider)
      .value
      ?.where(
        (draft) =>
            draft.state == DraftState.queued &&
            !draft.isOpen &&
            !tried.contains(draft.id),
      )
      .lastOrNull;

  /// Tries now, without waiting for the end of the delay.
  Future<void> run() async {
    final stop = _stop;
    if (stop.isCancelled || _isBusy) return;
    _timer?.cancel();
    _timer = null;
    _isBusy = true;
    await ref.read(draftsProvider.future);
    final delay = stop.isCancelled ? null : await _sendAll(stop);
    if (stop.isCancelled) return;
    _isBusy = false;
    state = Sending(sent: state.sent);
    if (delay != null) _wait(delay);
  }

  /// Gives the time to wait when something is left to send.
  Future<Duration?> _sendAll(CancelToken stop) async {
    final owner = ref.read(citizenIdProvider);
    final tried = <String>{};
    Duration? delay;
    while (true) {
      final draft = _next(tried);
      if (owner == null || draft == null) return delay;
      tried.add(draft.id);
      state = Sending(current: draft.id, sent: state.sent);
      // The app can close during the wait, and `ref` is then of no use.
      final drafts = ref.read(draftsProvider.notifier);
      final folder = ref.read(photoFolderProvider);
      try {
        final report = await ref
            .read(reportRepositoryProvider)
            .send(draft.content, cancel: stop);
        _failures = 0;
        if (!ref.mounted) return null;
        await drafts.remove(draft.id);
        await folder.delete(draft.content.photos);
        if (stop.isCancelled) return null;
        state = Sending(sent: report);
      } on ApiFailure catch (failure) {
        if (stop.isCancelled) return null;
        switch (failure) {
          case InvalidRequestFailure(:final fields):
            await drafts.save(
              owner,
              draft.copyWith(
                state: DraftState.attention,
                problems: fields.keys.toList(),
              ),
            );
          case ForbiddenFailure():
            await drafts.save(
              owner,
              draft.copyWith(state: DraftState.attention),
            );
          case CancelledFailure() || UnauthorizedFailure():
            // They go on after the next sign-in.
            return null;
          case TooManyRequestsFailure(:final retryAfter):
            return retryAfter ?? _nextDelay();
          case NetworkFailure() || TimeoutFailure():
            // The others would fail too.
            return _nextDelay();
          default:
            // It can be the fault of this report: the others go first.
            delay ??= _nextDelay();
        }
        if (stop.isCancelled) return null;
      }
    }
  }

  Duration _nextDelay() {
    final delay = _delay;
    _failures++;
    return delay;
  }
}

final sendingQueueProvider = NotifierProvider<SendingQueue, Sending>(
  SendingQueue.new,
);
