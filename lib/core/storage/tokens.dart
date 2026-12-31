/// The two keys of a session.
class Tokens {
  const Tokens({required this.access, required this.refresh});

  /// Reads the answer of the server, or a copy saved on the phone.
  ///
  /// Throws a [FormatException] when one is missing.
  factory Tokens.fromJson(Object? json) => switch (json) {
    {'access': final String access, 'refresh': final String refresh}
        when access.isNotEmpty && refresh.isNotEmpty =>
      Tokens(access: access, refresh: refresh),
    _ => throw const FormatException('A token is missing.'),
  };

  /// Goes with each request. Valid for 30 minutes.
  final String access;

  /// Gives new tokens, once. Valid for 14 days.
  final String refresh;

  Map<String, Object?> toJson() => {'access': access, 'refresh': refresh};

  /// Never the values: anyone who has them can use the account.
  @override
  String toString() => 'Tokens';
}
