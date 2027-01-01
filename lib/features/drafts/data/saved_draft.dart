import 'package:salam/features/reporting/data/report_draft.dart';

enum DraftState {
  /// The user has not finished it.
  draft,

  /// Finished. It leaves as soon as the server can be reached.
  queued,

  /// The server refused it. The user has to change something.
  attention,
}

/// A report that is kept on the phone.
class SavedDraft {
  const SavedDraft({
    required this.content,
    required this.step,
    required this.createdAt,
    this.state = DraftState.draft,
    this.problems = const [],
    this.isOpen = false,
  });

  final ReportDraft content;

  /// The name of the page where the user stopped.
  final String step;
  final DraftState state;

  /// The fields that the server refused.
  final List<String> problems;

  /// Whether it is on the screen. When it still is at the next start, the app
  /// was closed in the middle.
  final bool isOpen;
  final DateTime createdAt;

  String get id => content.clientRef;

  /// The same draft with its first date.
  SavedDraft since(DateTime createdAt) => SavedDraft(
    content: content,
    step: step,
    createdAt: createdAt,
    state: state,
    problems: problems,
    isOpen: isOpen,
  );

  SavedDraft copyWith({
    DraftState? state,
    List<String>? problems,
    bool? isOpen,
  }) => SavedDraft(
    content: content,
    step: step,
    createdAt: createdAt,
    state: state ?? this.state,
    problems: problems ?? this.problems,
    isOpen: isOpen ?? this.isOpen,
  );
}
