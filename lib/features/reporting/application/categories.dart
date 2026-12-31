import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salam/core/reports/category.dart';
import 'package:salam/features/reporting/data/category_repository.dart';

/// The categories that a new report can have.
///
/// The app is only for road damage, so the emergencies of the server stay out.
/// Without them, each report needs a photo.
final categoriesProvider = FutureProvider.autoDispose<List<Category>>((
  ref,
) async {
  final all = await ref.watch(categoryRepositoryProvider).readCategories();
  return [
    for (final category in all)
      if (category.group != CategoryGroup.emergency) category,
  ];
});
