import 'package:latlong2/latlong.dart';
import 'package:salam/core/reports/category.dart';
import 'package:salam/core/storage/app_database.dart';
import 'package:salam/features/drafts/data/draft_store.dart';
import 'package:salam/features/drafts/data/saved_draft.dart';
import 'package:salam/features/reporting/data/report_draft.dart';

import 'auth_data.dart';
import 'report_data.dart';

/// The drafts on the phone, in memory.
class FakeDrafts implements DraftStore {
  final owners = <String, String>{};
  final drafts = <String, SavedDraft>{};

  /// Whether the storage of the phone is broken.
  var isBroken = false;

  void _check() {
    if (isBroken) throw const StorageFailure();
  }

  @override
  Future<List<SavedDraft>> read(String owner) async {
    _check();
    return [
      for (final draft in drafts.values)
        if (owners[draft.id] == owner) draft,
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<void> write(String owner, SavedDraft draft) async {
    _check();
    owners[draft.id] = owner;
    drafts[draft.id] = SavedDraft(
      content: draft.content,
      step: draft.step,
      createdAt: drafts[draft.id]?.createdAt ?? draft.createdAt,
      state: draft.state,
      problems: draft.problems,
      isOpen: draft.isOpen,
    );
  }

  @override
  Future<void> delete(String id) async {
    _check();
    drafts.remove(id);
  }

  @override
  Future<void> deleteAll(String owner) async {
    _check();
    drafts.removeWhere((id, _) => owners[id] == owner);
  }

  @override
  Future<Set<String>> readPhotos() async {
    _check();
    return {for (final draft in drafts.values) ...draft.content.photos};
  }
}

/// A draft with everything in it. Its photo is `/ready/<name>.jpg`.
SavedDraft savedDraft(
  String name, {
  DraftState state = DraftState.draft,
  List<String> problems = const [],
  String step = 'submit',
  int day = 1,
}) => SavedDraft(
  content: ReportDraft.empty().copyWith(
    photos: ['/ready/$name.jpg'],
    category: Category.fromJson(categoryJson()),
    position: const ReportPosition(LatLng(18.1, -15.9)),
    description: name,
  ),
  step: step,
  state: state,
  problems: problems,
  createdAt: DateTime(2027, 1, day),
);

/// The drafts of [savedSession], one in each state.
FakeDrafts draftsOfEveryKind() {
  final fake = FakeDrafts();
  for (final state in DraftState.values) {
    final draft = savedDraft(state.name, state: state);
    fake.drafts[draft.id] = draft;
    fake.owners[draft.id] = savedSession().user.id;
  }
  return fake;
}
