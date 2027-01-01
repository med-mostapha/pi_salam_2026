import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:salam/core/storage/app_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../support/test_database.dart';

void main() {
  Future<List<String>> tables(AppDatabase database) => database.run((db) async {
    final rows = await db.query(
      'sqlite_master',
      where: "type = 'table' AND name NOT LIKE 'sqlite_%'",
      orderBy: 'name',
    );
    return [for (final row in rows) row['sql']! as String];
  });

  test('keeps what was written after the app was closed', () async {
    final files = testDatabase();
    final first = files.open();
    await first.run((db) => db.execute('CREATE TABLE notes (text TEXT)'));
    await first.run((db) => db.insert('notes', {'text': 'hello'}));
    await first.close();

    final rows = await files.open().run((db) => db.query('notes'));
    expect(rows.single['text'], 'hello');
  });

  test('a phone with an old version ends like a new one', () async {
    final fresh = await tables(testDatabase().open());
    for (var version = 1; version < AppDatabase.versions.length; version++) {
      final files = testDatabase();
      final old = await databaseFactoryFfi.openDatabase(
        files.path,
        options: OpenDatabaseOptions(
          version: version,
          onCreate: (db, _) async {
            for (final statements in AppDatabase.versions.take(version)) {
              for (final statement in statements) {
                await db.execute(statement);
              }
            }
          },
        ),
      );
      await old.close();
      expect(await tables(files.open()), fresh, reason: 'From $version.');
    }
  });

  test('says when the storage cannot be used, and tries again', () async {
    final files = testDatabase();
    Directory(files.path).createSync();
    final database = files.open();
    await expectLater(tables(database), throwsA(isA<StorageFailure>()));

    Directory(files.path).deleteSync();
    expect(await tables(database), isNotEmpty);
  });
}
