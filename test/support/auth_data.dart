import 'package:salam/features/auth/data/session.dart';

/// A session saved at the last start.
Session savedSession({
  String fullName = '',
  String role = 'citizen',
  String language = 'en',
}) => Session.fromJson(
  sessionJson(
    user: userJson(fullName: fullName, role: role, language: language),
  ),
);

/// The answers of the server about an account, as in
/// `pi_srv/apps/accounts/serializers.py`.
Map<String, Object?> userJson({
  String fullName = '',
  String role = 'citizen',
  String language = 'en',
}) => {
  'id': '0b7e7a0c-5c55-4b43-9a53-0f4f1f6c2f11',
  'phone': '+22222111222',
  'full_name': fullName,
  'role': role,
  'language': language,
  'created_at': '2026-12-31T10:20:30.123456Z',
};

Map<String, Object?> sessionJson({
  bool isNewUser = false,
  Map<String, Object?>? user,
}) => {
  'access': 'access-1',
  'refresh': 'refresh-1',
  'user': user ?? userJson(),
  'is_new_user': isNewUser,
};
