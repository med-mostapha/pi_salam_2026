import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/storage/app_database.dart';
import 'package:sqflite/sqflite.dart' show ConflictAlgorithm;

/// The last answers of the server, with their dates. They replace an answer
/// only when the server cannot be reached.
class Copies {
  /// [owner] is the account that the answers belong to. What belongs to nobody
  /// has an empty one.
  Copies(AppDatabase this._database, {required this._owner});

  /// Keeps nothing.
  Copies.none() : _database = null, _owner = '';

  static const _table = 'copies';

  final AppDatabase? _database;
  final String _owner;
  var _isClosed = false;

  /// Gives what [parse] makes of the answer to [ask], or of its copy. Only a
  /// copy has a date. Throws an [ApiFailure].
  Future<T> read<T>(
    String name,
    Future<Object?> Function() ask,
    T Function(Object? json, DateTime? savedAt) parse,
  ) => callApi(() async {
    final Object? json;
    try {
      json = await callApi(ask);
    } on ApiFailure catch (failure) {
      if (failure is! NetworkFailure && failure is! TimeoutFailure) rethrow;
      final copy = await _find(name);
      if (copy == null) rethrow;
      try {
        return parse(copy.json, copy.savedAt);
      } on FormatException {
        // An older version of the app wrote it.
        throw failure;
      }
    }
    final result = parse(json, null);
    unawaited(_keep(name, json));
    return result;
  });

  /// The account has left: an answer that is still on its way is not kept.
  void close() => _isClosed = true;

  Future<({Object? json, DateTime savedAt})?> _find(String name) async {
    try {
      final rows = await _database?.run(
        (db) => db.query(
          _table,
          where: 'owner = ? AND name = ?',
          whereArgs: [_owner, name],
        ),
      );
      if (rows == null || rows.isEmpty) return null;
      return (
        json: jsonDecode(rows.single['content']! as String),
        savedAt: DateTime.fromMillisecondsSinceEpoch(
          rows.single['saved_at']! as int,
        ),
      );
    } on StorageFailure {
      return null;
    }
  }

  Future<void> _keep(String name, Object? json) async {
    if (_isClosed) return;
    final values = {
      'owner': _owner,
      'name': name,
      'content': jsonEncode(json),
      'saved_at': clock.now().millisecondsSinceEpoch,
    };
    try {
      await _database?.run(
        (db) => db.insert(
          _table,
          values,
          conflictAlgorithm: ConflictAlgorithm.replace,
        ),
      );
    } on StorageFailure {
      // The app works without copies.
    }
  }

  /// Deletes every copy of [owner].
  static Future<void> deleteAll(AppDatabase database, String owner) => database
      .run((db) => db.delete(_table, where: 'owner = ?', whereArgs: [owner]));
}
