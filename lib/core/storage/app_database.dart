import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

/// The phone could not read or write its storage.
class StorageFailure implements Exception {
  const StorageFailure();
}

/// The database in the private folder of the app.
class AppDatabase {
  AppDatabase({this._factory, this.path = 'salam.db'});

  /// What each version adds to the one before it. Never change a version that
  /// is on a phone already: add another one.
  static const versions = [
    [
      '''
      CREATE TABLE drafts (
        client_ref TEXT PRIMARY KEY,
        owner TEXT NOT NULL,
        content TEXT NOT NULL,
        step TEXT NOT NULL,
        state TEXT NOT NULL,
        problems TEXT NOT NULL,
        is_open INTEGER NOT NULL,
        created_at INTEGER NOT NULL
      )
      ''',
      'CREATE INDEX drafts_owner ON drafts (owner, created_at)',
    ],
    [
      '''
      CREATE TABLE copies (
        owner TEXT NOT NULL,
        name TEXT NOT NULL,
        content TEXT NOT NULL,
        saved_at INTEGER NOT NULL,
        PRIMARY KEY (owner, name)
      )
      ''',
    ],
  ];

  final DatabaseFactory? _factory;
  final String path;
  Future<Database>? _opening;

  /// Runs [action] on the open database. Throws a [StorageFailure].
  Future<T> run<T>(Future<T> Function(Database database) action) async {
    try {
      return await action(await (_opening ??= _open()));
    } on Exception {
      throw const StorageFailure();
    }
  }

  Future<Database> _open() async {
    try {
      return await (_factory ?? databaseFactory).openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: versions.length,
          onCreate: (database, version) => _upgrade(database, 0, version),
          onUpgrade: _upgrade,
        ),
      );
    } on Exception {
      // The next call tries again.
      _opening = null;
      rethrow;
    }
  }

  static Future<void> _upgrade(Database database, int from, int to) async {
    for (final statements in versions.getRange(from, to)) {
      for (final statement in statements) {
        await database.execute(statement);
      }
    }
  }

  Future<void> close() async {
    final opening = _opening;
    _opening = null;
    await (await opening)?.close();
  }
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});
