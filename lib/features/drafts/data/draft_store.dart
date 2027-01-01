import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salam/core/storage/app_database.dart';
import 'package:salam/features/drafts/data/saved_draft.dart';
import 'package:salam/features/reporting/data/report_draft.dart';

/// Keeps the drafts of each account in the database. Their photos stay in the
/// photo folder. Every method throws a [StorageFailure].
class DraftStore {
  const DraftStore(this._database);

  static const _table = 'drafts';

  final AppDatabase _database;

  /// The drafts of [owner], the newest first.
  Future<List<SavedDraft>> read(String owner) => _database.run((db) async {
    final rows = await db.query(
      _table,
      where: 'owner = ?',
      whereArgs: [owner],
      orderBy: 'created_at DESC',
    );
    return [for (final row in rows) ?_parse(row)];
  });

  /// Adds [draft], or replaces it. The first date stays.
  Future<void> write(String owner, SavedDraft draft) => _database.run(
    (db) => db.transaction((transaction) async {
      final values = {
        'owner': owner,
        'content': jsonEncode(draft.content),
        'step': draft.step,
        'state': draft.state.name,
        'problems': jsonEncode(draft.problems),
        'is_open': draft.isOpen ? 1 : 0,
      };
      final changed = await transaction.update(
        _table,
        values,
        where: 'client_ref = ?',
        whereArgs: [draft.id],
      );
      if (changed > 0) return;
      await transaction.insert(_table, {
        ...values,
        'client_ref': draft.id,
        'created_at': draft.createdAt.millisecondsSinceEpoch,
      });
    }),
  );

  Future<void> delete(String id) => _database.run(
    (db) => db.delete(_table, where: 'client_ref = ?', whereArgs: [id]),
  );

  Future<void> deleteAll(String owner) => _database.run(
    (db) => db.delete(_table, where: 'owner = ?', whereArgs: [owner]),
  );

  /// The photos of every account, so that the others can be deleted.
  Future<Set<String>> readPhotos() => _database.run((db) async {
    final rows = await db.query(_table, columns: ['content']);
    return {
      for (final row in rows)
        if (jsonDecode(row['content']! as String) case {
          'photos': final List<Object?> photos,
        })
          ...photos.whereType<String>(),
    };
  });

  /// Null for a draft of a version that the app no longer understands.
  static SavedDraft? _parse(Map<String, Object?> row) {
    try {
      return SavedDraft(
        content: ReportDraft.fromJson(jsonDecode(row['content']! as String)),
        step: row['step']! as String,
        state: DraftState.values.asNameMap()[row['state']] ?? DraftState.draft,
        problems: (jsonDecode(row['problems']! as String) as List<Object?>)
            .cast<String>(),
        isOpen: row['is_open'] == 1,
        createdAt: DateTime.fromMillisecondsSinceEpoch(
          row['created_at']! as int,
        ),
      );
    } on FormatException {
      return null;
    }
  }
}

final draftStoreProvider = Provider<DraftStore>(
  (ref) => DraftStore(ref.watch(appDatabaseProvider)),
);
