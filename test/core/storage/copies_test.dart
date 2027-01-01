import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/storage/app_database.dart';
import 'package:salam/core/storage/copies.dart';

import '../../support/test_database.dart';

void main() {
  late AppDatabase database;
  setUp(() => database = testDatabase().open());

  Future<(Object?, DateTime?)> read(
    Copies copies,
    FutureOr<Object?> Function() ask, {
    String name = 'list',
  }) => copies.read(name, () async => ask(), (json, savedAt) {
    if (json is! List) throw const FormatException();
    return (json, savedAt);
  });
  Object? offline() => throw const NetworkFailure();

  test('a copy with its date replaces the server when it is away', () async {
    final copies = Copies(database, owner: 'me');
    final date = DateTime(2027, 1, 1, 12);
    await withClock(Clock.fixed(date), () async {
      final (json, savedAt) = await read(copies, () => ['حفرة', 1]);
      expect(json, ['حفرة', 1]);
      expect(savedAt, isNull);
    });

    for (final failure in [const NetworkFailure(), const TimeoutFailure()]) {
      final (json, savedAt) = await read(copies, () => throw failure);
      expect(json, ['حفرة', 1]);
      expect(savedAt, date);
    }
  });

  test('an answer of the server is never hidden by a copy', () async {
    final copies = Copies(database, owner: 'me');
    await read(copies, () => ['old']);
    for (final failure in [
      const ForbiddenFailure(),
      const UnauthorizedFailure(),
      const ServerFailure(500),
    ]) {
      await expectLater(read(copies, () => throw failure), throwsA(failure));
    }
    await read(copies, () => ['new']);
    expect((await read(copies, offline)).$1, ['new']);
  });

  test('another account or another list has no copy', () async {
    await read(Copies(database, owner: 'me'), () => ['mine']);
    final failure = throwsA(isA<NetworkFailure>());
    await expectLater(read(Copies(database, owner: 'you'), offline), failure);
    await expectLater(
      read(Copies(database, owner: 'me'), offline, name: 'other'),
      failure,
    );
    await expectLater(read(Copies.none(), offline), failure);

    await Copies.deleteAll(database, 'me');
    await expectLater(read(Copies(database, owner: 'me'), offline), failure);
  });

  test('an answer that cannot be read is not kept', () async {
    final copies = Copies(database, owner: 'me');
    await read(copies, () => ['good']);
    await expectLater(
      read(copies, () => 'bad'),
      throwsA(isA<UnexpectedFailure>()),
    );
    expect((await read(copies, offline)).$1, ['good']);
  });

  test('nothing is kept for an account that has left meanwhile', () async {
    final copies = Copies(database, owner: 'me');
    final answer = Completer<Object?>();
    final reading = read(copies, () => answer.future);
    copies.close();
    answer.complete(['late']);
    await reading;
    await expectLater(
      read(Copies(database, owner: 'me'), offline),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
