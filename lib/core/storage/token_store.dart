import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:salam/core/storage/tokens.dart';

/// Holds the tokens in memory and keeps an encrypted copy on the phone.
class TokenStore {
  TokenStore({this._current});

  static const _key = 'tokens';
  static const _storage = FlutterSecureStorage();

  final _expirations = StreamController<void>.broadcast(sync: true);
  Tokens? _current;
  var _session = 0;

  /// The copy of the last start, or null when there is none.
  static Future<Tokens?> readSaved() async {
    try {
      final saved = await _storage.read(key: _key);
      return saved == null ? null : Tokens.fromJson(jsonDecode(saved));
    } on Exception {
      // The app must still open when the phone cannot read its safe.
      return null;
    }
  }

  /// The tokens to use now, or null when nobody is signed in.
  Tokens? get current => _current;

  /// Changes with each sign-in and each sign-out, not with new tokens. Tells
  /// whether an answer that arrives late is still for the same person.
  int get session => _session;

  /// Tells that the server has ended the session.
  Stream<void> get expirations => _expirations.stream;

  /// Someone has signed in.
  Future<void> start(Tokens tokens) {
    _session++;
    return replace(tokens);
  }

  /// The same person has new tokens. The server already refuses the old ones.
  Future<void> replace(Tokens tokens) async {
    _current = tokens;
    try {
      await _storage.write(key: _key, value: jsonEncode(tokens));
    } on Exception {
      // The session goes on in memory. The next start asks for a new code.
    }
  }

  /// Nobody is signed in any more.
  Future<void> clear() async {
    _session++;
    _current = null;
    try {
      await _storage.delete(key: _key);
    } on Exception {
      // The phone cannot delete the copy. After a sign-out, the server refuses
      // it anyway.
    }
  }

  /// The server refuses the tokens.
  Future<void> expire() async {
    await clear();
    _expirations.add(null);
  }

  Future<void> dispose() => _expirations.close();
}

/// The tokens of the last start, read before the first frame.
final savedTokensProvider = Provider<Tokens?>((ref) => null);

final tokenStoreProvider = Provider<TokenStore>((ref) {
  final store = TokenStore(current: ref.watch(savedTokensProvider));
  ref.onDispose(store.dispose);
  return store;
});
