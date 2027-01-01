import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:salam/core/network/network_status.dart';
import 'package:salam/core/storage/app_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// A real database in a new folder, deleted after the test.
({AppDatabase Function() open, String path}) testDatabase() {
  final folder = Directory.systemTemp.createTempSync('salam_db');
  final path = '${folder.path}/salam.db';
  final opened = <AppDatabase>[];
  addTearDown(() async {
    for (final database in opened) {
      await database.close();
    }
    folder.deleteSync(recursive: true);
  });
  return (
    open: () {
      final database = AppDatabase(factory: databaseFactoryFfi, path: path);
      opened.add(database);
      return database;
    },
    path: path,
  );
}

/// A phone whose storage is broken, with a network that never changes. For
/// tests that open the app and do not care about them.
final barePhone = [
  appDatabaseProvider.overrideWithValue(AppDatabase(factory: _NoDatabase())),
  networkChangesProvider.overrideWithValue(const Stream.empty()),
];

class _NoDatabase implements DatabaseFactory {
  @override
  Object? noSuchMethod(Invocation invocation) =>
      throw Exception('There is no database in this test.');
}
