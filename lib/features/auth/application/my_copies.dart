import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salam/core/storage/app_database.dart';
import 'package:salam/core/storage/copies.dart';
import 'package:salam/features/auth/application/session_controller.dart';

/// The copies that belong to the citizen who is signed in.
/// An expired session keeps them: the same person usually comes back.
final myCopiesProvider = Provider<Copies>((ref) {
  final user = ref.watch(citizenIdProvider);
  if (user == null) return Copies.none();
  final copies = Copies(ref.watch(appDatabaseProvider), owner: user);
  ref.onDispose(copies.close);
  return copies;
});
