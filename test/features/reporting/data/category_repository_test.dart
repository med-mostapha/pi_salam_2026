import 'package:flutter_test/flutter_test.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/reports/category.dart';
import 'package:salam/features/reporting/data/category_repository.dart';
import 'package:salam/l10n/language.dart';

import '../../../support/local_server.dart';
import '../../../support/report_data.dart';

void main() {
  Future<CategoryRepository> repositoryThatGets(Object? answer) async {
    final server = await startLocalServer((request) {
      expect('${request.method} ${request.uri}', 'GET /api/v1/categories/');
      return request.answerJson(200, answer);
    });
    return CategoryRepository(createApiClient(localConfig(server.port)));
  }

  test('reads the categories with their names', () async {
    final repository = await repositoryThatGets([
      categoryJson(),
      categoryJson(code: 'new-one', group: 'a-new-group'),
    ]);

    final [pothole, unknown] = await repository.readCategories();

    expect(pothole.code, 'pothole');
    expect(pothole.group, CategoryGroup.road);
    expect(pothole.duplicateRadius, 30);
    expect(AppLanguage.values.map(pothole.name), [
      'حفرة في الطريق',
      'Nid-de-poule',
      'Pothole',
    ]);
    expect(unknown.group, CategoryGroup.unknown);
  });

  test('a category can be saved on the phone and read again', () {
    final saved = Category.fromJson(categoryJson()).toJson();

    expect(Category.fromJson(saved).toJson(), saved);
  });

  for (final answer in [
    {'results': <Object?>[]},
    [categoryJson()..remove('duplicate_radius')],
    [categoryJson()..remove('name_ar')],
  ]) {
    test('an answer that is not understood is an error: $answer', () async {
      final repository = await repositoryThatGets(answer);

      await expectLater(
        repository.readCategories(),
        throwsA(isA<UnexpectedFailure>()),
      );
    });
  }
}
