import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:salam/core/storage/tokens.dart';
import 'package:salam/features/auth/data/session.dart';
import 'package:salam/features/auth/data/user.dart';
import 'package:salam/l10n/language.dart';

import '../../../support/auth_data.dart';

void main() {
  test('reads the answer to a correct code', () {
    final session = Session.fromJson(sessionJson(isNewUser: true));

    expect(session.tokens.access, 'access-1');
    expect(session.tokens.refresh, 'refresh-1');
    expect(session.isNewUser, isTrue);
    expect(session.user.phone, '+22222111222');
    expect(session.user.fullName, isEmpty);
    expect(session.user.role, UserRole.citizen);
    expect(session.user.language, AppLanguage.en);
    expect(
      session.user.createdAt,
      DateTime.utc(2026, 12, 31, 10, 20, 30, 123, 456),
    );
  });

  test('knows every role of the server, and accepts a new one', () {
    for (final (name, role) in [
      ('citizen', UserRole.citizen),
      ('agent', UserRole.agent),
      ('operator', UserRole.operator),
      ('chief', UserRole.chief),
      ('inspector', UserRole.unknown),
    ]) {
      expect(User.fromJson(userJson(role: name)).role, role);
    }
  });

  test('a user can be saved and read again', () {
    final json = userJson(fullName: 'محمد', language: 'ar');
    final saved = jsonEncode(User.fromJson(json).toJson());

    expect(User.fromJson(jsonDecode(saved)).toJson(), json);
  });

  test('a missing field is an error', () {
    for (final field in userJson().keys) {
      expect(
        () => User.fromJson(userJson()..remove(field)),
        throwsFormatException,
        reason: field,
      );
    }
    for (final field in sessionJson().keys) {
      expect(
        () => Session.fromJson(sessionJson()..remove(field)),
        throwsFormatException,
        reason: field,
      );
    }
    expect(() => Session.fromJson('<html>'), throwsFormatException);
    expect(
      () => Tokens.fromJson({'access': '', 'refresh': 'b'}),
      throwsFormatException,
    );
  });

  test('logs hold no token and no personal data', () {
    final session = Session.fromJson(
      sessionJson(user: userJson(fullName: 'Mariem')),
    );

    expect('${session.tokens}', isNot(contains('-1')));
    expect('${session.user}', isNot(anyOf(contains('222'), contains('Mari'))));
  });
}
