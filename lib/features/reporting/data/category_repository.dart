import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/network/api_paths.dart';
import 'package:salam/core/reports/category.dart';
import 'package:salam/core/storage/app_database.dart';
import 'package:salam/core/storage/copies.dart';

class CategoryRepository {
  CategoryRepository(this._client, {Copies? copies})
    : _copies = copies ?? Copies.none();

  final Dio _client;
  final Copies _copies;

  /// The categories in use, or the last known ones without the server: it
  /// refuses a report whose category is gone. Throws an [ApiFailure].
  Future<List<Category>> readCategories() => _copies.read(
    'categories',
    () async => (await _client.get<Object?>(ApiPaths.categories)).data,
    (json, _) => switch (json) {
      final List<Object?> items => items.map(Category.fromJson).toList(),
      _ => throw const FormatException('The categories are not a list.'),
    },
  );
}

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => CategoryRepository(
    ref.watch(apiClientProvider),
    // They are the same for everyone.
    copies: Copies(ref.watch(appDatabaseProvider), owner: ''),
  ),
);
