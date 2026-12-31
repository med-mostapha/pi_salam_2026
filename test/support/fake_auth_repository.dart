import 'dart:async';

import 'package:dio/dio.dart' show CancelToken;
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/features/auth/data/auth_repository.dart';
import 'package:salam/features/auth/data/session.dart';
import 'package:salam/features/auth/data/user.dart';
import 'package:salam/l10n/language.dart';

import 'auth_data.dart';

/// A server that answers at once, or fails as told.
class FakeAuthRepository implements AuthRepository {
  /// What was asked, in order.
  final calls = <String>[];

  /// The answer to the next calls. None means success.
  ApiFailure? failure;

  /// Holds the answers back until it completes.
  Completer<void>? pause;

  var session = Session.fromJson(sessionJson());

  Future<void> _answer(String call) async {
    calls.add(call);
    await pause?.future;
    if (failure != null) throw failure!;
  }

  @override
  Future<void> requestCode({
    required String phone,
    required AppLanguage language,
  }) => _answer('request $phone ${language.name}');

  @override
  Future<Session> verifyCode({
    required String phone,
    required String code,
    required AppLanguage language,
  }) async {
    await _answer('verify $phone $code ${language.name}');
    return session;
  }

  @override
  Future<void> signOut(CancelToken limit) => Future.any([
    _answer('sign out'),
    limit.whenCancel.then((_) => throw const CancelledFailure()),
  ]);

  /// The profile on the server, as JSON.
  Map<String, Object?> user = userJson();

  @override
  Future<User> readUser() async {
    await _answer('read user');
    return User.fromJson(user);
  }

  @override
  Future<User> updateUser({String? fullName, AppLanguage? language}) async {
    await _answer('update user $fullName ${language?.name}');
    user = {...user, 'full_name': ?fullName, 'language': ?language?.name};
    return User.fromJson(user);
  }
}
