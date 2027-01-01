import 'dart:async';

import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/storage/app_database.dart';
import 'package:salam/core/storage/copies.dart';
import 'package:salam/core/storage/token_store.dart';
import 'package:salam/features/auth/data/auth_repository.dart';
import 'package:salam/features/auth/data/session.dart';
import 'package:salam/features/auth/data/session_store.dart';
import 'package:salam/features/auth/data/user.dart';
import 'package:salam/l10n/language.dart';

/// Whether someone is signed in.
sealed class SessionState {
  const SessionState();
}

final class SignedOut extends SessionState {
  const SignedOut({this.hasExpired = false});

  /// Whether the server ended the session, not the user.
  final bool hasExpired;
}

final class SignedIn extends SessionState {
  const SignedIn(this.user, {this.asksName = false});

  final User user;

  /// Whether a new user can still give a name before the first page.
  final bool asksName;
}

/// The profile of the last start, read before the first frame.
final savedUserProvider = Provider<User?>((ref) => null);

final sessionProvider = NotifierProvider<SessionController, SessionState>(
  SessionController.new,
);

/// The id of the citizen who is signed in. What belongs to one person watches it,
/// so that the next person starts without it.
final citizenIdProvider = Provider<String?>(
  (ref) => switch (ref.watch(sessionProvider)) {
    SignedIn(:final user) when user.role == UserRole.citizen => user.id,
    _ => null,
  },
);

class SessionController extends Notifier<SessionState> {
  /// How long the user waits for the server before the phone signs out alone.
  static const _signOutLimit = Duration(seconds: 10);

  TokenStore get _tokens => ref.read(tokenStoreProvider);
  AuthRepository get _server => ref.read(authRepositoryProvider);
  UserStore get _users => ref.read(userStoreProvider);
  bool get _asksName => switch (state) {
    SignedIn(:final asksName) => asksName,
    SignedOut() => false,
  };

  @override
  SessionState build() {
    final tokens = ref.watch(tokenStoreProvider);
    final expirations = tokens.expirations.listen((_) {
      state = const SignedOut(hasExpired: true);
      unawaited(_users.clear());
    });
    ref.onDispose(expirations.cancel);

    ref.listen(languageProvider, (_, language) {
      if (language != null) unawaited(_saveLanguage(language));
    });

    final user = ref.watch(savedUserProvider);
    return tokens.current == null || user == null
        ? const SignedOut()
        : SignedIn(user);
  }

  /// Someone has just signed in, with the app in [language].
  Future<void> start(Session session, AppLanguage language) async {
    await _tokens.start(session.tokens);
    await _users.write(session.user);
    state = SignedIn(
      session.user,
      asksName: session.isNewUser && session.user.fullName.isEmpty,
    );
    unawaited(_saveLanguage(language));
  }

  /// Signs out on the server when it answers, and always on this phone. What the
  /// server said to this person leaves the phone too.
  Future<void> signOut() async {
    final user = switch (state) {
      SignedIn(:final user) => user.id,
      SignedOut() => null,
    };
    final limit = CancelToken();
    final timer = Timer(_signOutLimit, limit.cancel);
    try {
      await _server.signOut(limit);
    } on ApiFailure {
      // The tokens leave the phone below, so nobody can use them any more.
    } finally {
      timer.cancel();
    }
    await _tokens.clear();
    await _users.clear();
    state = const SignedOut();
    if (user == null) return;
    try {
      await Copies.deleteAll(ref.read(appDatabaseProvider), user);
    } on StorageFailure {
      // Then there were none to read either.
    }
  }

  /// Reads the profile again: a name, a role or the whole account can change
  /// on the server. Without a connection, the saved profile stays.
  Future<void> reload() async {
    if (state is! SignedIn) return;
    final session = _tokens.session;
    try {
      await _keep(await _server.readUser(), session);
    } on ApiFailure {
      return;
    }
    final language = ref.read(languageProvider);
    if (language != null) await _saveLanguage(language);
  }

  /// Changes the name. An empty one deletes it.
  ///
  /// Throws an [ApiFailure] when the server does not save it.
  Future<void> saveName(String name) async {
    final session = _tokens.session;
    final user = await _server.updateUser(fullName: name.trim());
    await _keep(user, session, asksName: false);
  }

  /// Goes on without a name. The profile can add one later.
  void skipName() {
    if (state case SignedIn(:final user)) state = SignedIn(user);
  }

  /// Gives the server the language of the app, for its notifications. When it
  /// fails, the next start of the app tries again.
  Future<void> _saveLanguage(AppLanguage language) async {
    if (state case SignedIn(:final user) when user.language != language) {
      final session = _tokens.session;
      try {
        await _keep(await _server.updateUser(language: language), session);
      } on ApiFailure {
        return;
      }
      // The user may have changed it again before the answer.
      final latest = ref.read(languageProvider) ?? language;
      if (latest != language) await _saveLanguage(latest);
    }
  }

  /// Shows and saves [user], unless the session has changed meanwhile.
  Future<void> _keep(User user, int session, {bool? asksName}) async {
    if (session != _tokens.session) return;
    state = SignedIn(user, asksName: asksName ?? _asksName);
    await _users.write(user);
  }
}
