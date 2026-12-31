import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salam/features/connection/data/connection_repository.dart';

/// Checks the server once. Invalidate this provider to check again.
final serverCheckProvider = FutureProvider.autoDispose<void>(
  (ref) => ref.watch(connectionRepositoryProvider).check(),
);
