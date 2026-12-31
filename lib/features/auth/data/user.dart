import 'package:salam/l10n/language.dart';

/// What an account may do. Only [citizen] can use this app.
enum UserRole { citizen, agent, operator, chief, unknown }

/// The owner of the session.
class User {
  const User({
    required this.id,
    required this.phone,
    required this.fullName,
    required this.role,
    required this.language,
    required this.createdAt,
  });

  /// Reads the answer of the server, or a copy saved on the phone.
  ///
  /// Throws a [FormatException] when a field is missing.
  factory User.fromJson(Object? json) => switch (json) {
    {
      'id': final String id,
      'phone': final String phone,
      'full_name': final String fullName,
      'role': final String role,
      'language': final String language,
      'created_at': final String createdAt,
    } =>
      User(
        id: id,
        phone: phone,
        fullName: fullName,
        role: UserRole.values.asNameMap()[role] ?? UserRole.unknown,
        language: AppLanguage.values.asNameMap()[language],
        createdAt: DateTime.parse(createdAt),
      ),
    _ => throw const FormatException('A field of the user is missing.'),
  };

  final String id;

  /// With the country code, such as `+22222111222`.
  final String phone;

  /// Empty until the user gives one.
  final String fullName;
  final UserRole role;

  /// The language of the notifications. Null when the app does not know it.
  final AppLanguage? language;
  final DateTime createdAt;

  Map<String, Object?> toJson() => {
    'id': id,
    'phone': phone,
    'full_name': fullName,
    'role': role.name,
    'language': language?.name ?? '',
    'created_at': createdAt.toIso8601String(),
  };

  /// No phone number and no name, so that logs hold no personal data.
  @override
  String toString() => 'User($id, ${role.name})';
}
