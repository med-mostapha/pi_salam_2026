import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:salam/core/storage/token_store.dart';
import 'package:salam/features/auth/data/session.dart';
import 'package:salam/features/auth/data/user.dart';

/// Keeps an encrypted copy of the profile, so that the app opens without a
/// connection.
class UserStore {
  static const _key = 'user';
  static const _storage = FlutterSecureStorage();

  /// The saved profile, or null when there is none.
  Future<User?> read() async {
    try {
      final saved = await _storage.read(key: _key);
      return saved == null ? null : User.fromJson(jsonDecode(saved));
    } on Exception {
      // The app must still open when the phone cannot read its safe.
      return null;
    }
  }

  Future<void> write(User user) async {
    try {
      await _storage.write(key: _key, value: jsonEncode(user));
    } on Exception {
      // The profile stays in memory until the app closes.
    }
  }

  Future<void> clear() async {
    try {
      await _storage.delete(key: _key);
    } on Exception {
      // Without its tokens, a saved profile is ignored.
    }
  }
}

final userStoreProvider = Provider<UserStore>((ref) => UserStore());

/// The session of the last start, or null when nobody was signed in.
Future<Session?> readSavedSession() async {
  final (tokens, user) = await (
    TokenStore.readSaved(),
    UserStore().read(),
  ).wait;
  return tokens == null || user == null
      ? null
      : Session(tokens: tokens, user: user);
}
