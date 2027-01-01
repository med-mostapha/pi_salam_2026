import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:salam/core/reports/category.dart';
import 'package:salam/core/storage/app_database.dart';
import 'package:salam/features/drafts/data/draft_store.dart';
import 'package:salam/features/drafts/data/saved_draft.dart';
import 'package:salam/features/reporting/data/report_draft.dart';

import '../../support/report_data.dart';
import '../../support/test_database.dart';

void main() {
  late AppDatabase Function() open;
  late AppDatabase database;
  late DraftStore store;
  setUp(() {
    open = testDatabase().open;
    database = open();
    store = DraftStore(database);
  });

  SavedDraft draft({
    String photo = '/ready/1.jpg',
    int day = 1,
    DraftState state = DraftState.draft,
  }) => SavedDraft(
    content: ReportDraft.empty().copyWith(
      photos: [photo],
      category: Category.fromJson(categoryJson()),
      position: const ReportPosition(LatLng(18.1, -15.9), accuracy: 12),
      description: "L'été 'حفرة'",
    ),
    step: 'submit',
    state: state,
    problems: const ['category'],
    isOpen: true,
    createdAt: DateTime(2027, 1, day),
  );

  test('a draft is the same after the app was closed', () async {
    final saved = draft(state: DraftState.queued);
    await store.write('me', saved);
    await database.close();

    final read = (await DraftStore(open()).read('me')).single;
    expect(read.content.toJson(), saved.content.toJson());
    expect(read.step, 'submit');
    expect(read.state, DraftState.queued);
    expect(read.problems, ['category']);
    expect(read.isOpen, isTrue);
    expect(read.createdAt, saved.createdAt);
  });

  test('a change keeps one draft, with its first date', () async {
    final saved = draft();
    await store.write('me', saved);
    await store.write(
      'me',
      SavedDraft(
        content: saved.content.copyWith(description: 'New'),
        step: 'location',
        createdAt: DateTime(2027, 2),
      ),
    );

    final read = (await store.read('me')).single;
    expect(read.content.description, 'New');
    expect(read.createdAt, saved.createdAt);
  });

  test('each account sees its own, the newest first', () async {
    final old = draft();
    final recent = draft(day: 2, photo: '/ready/2.jpg');
    await store.write('me', old);
    await store.write('me', recent);
    await store.write('other', draft(photo: '/ready/3.jpg'));

    expect(
      [for (final one in await store.read('me')) one.id],
      [recent.id, old.id],
    );
    expect(await store.readPhotos(), {
      for (var i = 1; i < 4; i++) '/ready/$i.jpg',
    });

    await store.delete(old.id);
    expect(await store.read('me'), hasLength(1));
    await store.deleteAll('me');
    expect(await store.read('me'), isEmpty);
    expect(await store.read('other'), hasLength(1));
  });

  test('a draft that cannot be read does not hide the others', () async {
    await store.write('me', draft());
    await store.write('me', draft(day: 2));
    await database.run(
      (db) => db.update('drafts', {
        'content': '{"photos": ["/ready/9.jpg"]}',
      }, where: 'created_at = ${DateTime(2027).millisecondsSinceEpoch}'),
    );
    expect(await store.read('me'), hasLength(1));
    expect(await store.readPhotos(), contains('/ready/9.jpg'));
  });
}
