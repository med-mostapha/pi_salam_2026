import 'package:salam/core/storage/tokens.dart';
import 'package:salam/features/auth/data/user.dart';

/// Who is signed in, with the tokens of the account.
class Session {
  const Session({
    required this.tokens,
    required this.user,
    this.isNewUser = false,
  });

  /// Reads the answer of the server to a correct code.
  ///
  /// Throws a [FormatException] when a field is missing.
  factory Session.fromJson(Object? json) => switch (json) {
    {'user': final Object? user, 'is_new_user': final bool isNewUser} =>
      Session(
        tokens: Tokens.fromJson(json),
        user: User.fromJson(user),
        isNewUser: isNewUser,
      ),
    _ => throw const FormatException('A field of the session is missing.'),
  };

  final Tokens tokens;
  final User user;

  /// Whether this sign-in created the account.
  final bool isNewUser;
}
