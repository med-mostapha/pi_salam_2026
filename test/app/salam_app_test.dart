import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/app/salam_app.dart';

void main() {
  testWidgets('the app starts', (tester) async {
    await tester.pumpWidget(const SalamApp());

    expect(find.byType(Scaffold), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
