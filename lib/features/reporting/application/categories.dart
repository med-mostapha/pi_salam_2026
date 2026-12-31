import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salam/core/reports/category.dart';
import 'package:salam/features/reporting/data/category_repository.dart';

/// The categories that a new report can have.
final categoriesProvider = FutureProvider.autoDispose<List<Category>>(
  (ref) => ref.watch(categoryRepositoryProvider).readCategories(),
);
