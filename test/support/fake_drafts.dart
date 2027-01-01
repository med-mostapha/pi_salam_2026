import 'package:salam/core/storage/app_database.dart';
import 'package:salam/features/drafts/data/draft_store.dart';
import 'package:salam/features/drafts/data/saved_draft.dart';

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
