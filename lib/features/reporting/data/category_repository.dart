import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/network/api_paths.dart';
import 'package:salam/core/reports/category.dart';

class CategoryRepository {
  const CategoryRepository(this._client);

  final Dio _client;

  /// The categories in use. Throws an [ApiFailure] when it fails.
  Future<List<Category>> readCategories() => callApi(() async {
    final response = await _client.get<Object?>(ApiPaths.categories);
    return switch (response.data) {
      final List<Object?> items => items.map(Category.fromJson).toList(),
      _ => throw const FormatException('The categories are not a list.'),
    };
  });
}

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => CategoryRepository(ref.watch(apiClientProvider)),
);
