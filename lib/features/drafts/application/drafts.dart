import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salam/core/storage/app_database.dart';
import 'package:salam/features/auth/application/session_controller.dart';
import 'package:salam/features/drafts/data/draft_store.dart';
import 'package:salam/features/drafts/data/saved_draft.dart';

/// The reports of the user that are still on the phone, the newest first.
///
/// When the storage of the phone does not work, they stay in memory until the
/// app closes.
class Drafts extends AsyncNotifier<List<SavedDraft>> {
  DraftStore get _store => ref.read(draftStoreProvider);

  @override
  Future<List<SavedDraft>> build() async {
    final user = ref.watch(citizenIdProvider);
    if (user == null) return const [];
    try {
      return await ref.watch(draftStoreProvider).read(user);
    } on StorageFailure {
      return const [];
    }
  }

  /// Adds [draft] for [owner], or replaces it.
  Future<void> save(String owner, SavedDraft draft) async {
    final writing = _quietly(_store.write(owner, draft));
    if (ref.read(citizenIdProvider) == owner) {
      _change((list) {
        final place = list.indexWhere((other) => other.id == draft.id);
        return place < 0
            ? [draft, ...list]
            : ([...list]..[place] = draft.since(list[place].createdAt));
      });
    }
    await writing;
  }

  /// Forgets a draft. Its photos are the business of the caller.
  Future<void> remove(String id) async {
    final deleting = _quietly(_store.delete(id));
    _change((list) => list.where((draft) => draft.id != id).toList());
    await deleting;
  }

  /// Forgets every draft of [owner], and gives their photos.
  Future<List<String>> removeAll(String owner) async {
    try {
      final drafts = await _store.read(owner);
      await _store.deleteAll(owner);
      return [for (final draft in drafts) ...draft.content.photos];
    } on StorageFailure {
      return const [];
    }
  }

  /// The draft of [owner] that was on the screen when the app was closed. It is
  /// given only once.
  Future<SavedDraft?> takeOpen(String owner) async {
    try {
      final open = (await _store.read(owner))
          .where((draft) => draft.isOpen)
          .firstOrNull;
      if (open == null || !ref.mounted) return null;
      await save(owner, open.copyWith(isOpen: false));
      return open;
    } on StorageFailure {
      return null;
    }
  }

  /// The photos of every account, or null when they are not known.
  Future<Set<String>?> readPhotos() async {
    try {
      return await _store.readPhotos();
    } on StorageFailure {
      return null;
    }
  }

  void _change(List<SavedDraft> Function(List<SavedDraft> list) change) {
    final list = state.value;
    // While the list is being read, it can miss the change.
    list == null ? ref.invalidateSelf() : state = AsyncData(change(list));
  }

  Future<void> _quietly(Future<void> writing) async {
    try {
      await writing;
    } on StorageFailure {
      // The draft is still in memory.
    }
  }
}

final draftsProvider = AsyncNotifierProvider<Drafts, List<SavedDraft>>(
  Drafts.new,
);
