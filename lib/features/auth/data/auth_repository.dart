import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/network/api_paths.dart';
import 'package:salam/core/utils/digits.dart';
import 'package:salam/features/auth/data/session.dart';
import 'package:salam/features/auth/data/user.dart';
import 'package:salam/l10n/language.dart';

/// Sign-in by SMS, and the profile. Every method throws an [ApiFailure] when it fails.
class AuthRepository {
  const AuthRepository(this._client);

  final Dio _client;

  /// Asks the server to send a code to [phone] in [language].
  ///
  /// The server gives the same answer when the number may not sign in. It
  /// refuses a second code within 60 seconds, and a sixth one within an hour.
  Future<void> requestCode({
    required String phone,
    required AppLanguage language,
  }) => callApi(
    () => _client.post<void>(
      ApiPaths.requestCode,
      data: {'phone': phone, 'language': language.name},
    ),
  );

  /// Signs in, and creates the account at the first sign-in.
  ///
  /// [language] becomes the one of a new account. A wrong, old or blocked code
  /// all give the same refusal of `code`.
  Future<Session> verifyCode({
    required String phone,
    required String code,
    required AppLanguage language,
  }) => callApi(() async {
    final response = await _client.post<Object?>(
      ApiPaths.verifyCode,
      data: {
        'phone': phone,
        'code': toLatinDigits(code),
        'language': language.name,
      },
    );
    return Session.fromJson(response.data);
  });

  /// Makes the server refuse the refresh token. The client adds the token.
  Future<void> signOut(CancelToken limit) =>
      callApi(() => _client.post<void>(ApiPaths.signOut, cancelToken: limit));

  /// The profile of the person who is signed in.
  Future<User> readUser() => callApi(
    () async => User.fromJson((await _client.get<Object?>(ApiPaths.me)).data),
  );

  /// Changes the values that are given, and gives the new profile.
  Future<User> updateUser({String? fullName, AppLanguage? language}) =>
      callApi(() async {
        final response = await _client.patch<Object?>(
          ApiPaths.me,
          data: {'full_name': ?fullName, 'language': ?language?.name},
        );
        return User.fromJson(response.data);
      });
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(apiClientProvider)),
);
