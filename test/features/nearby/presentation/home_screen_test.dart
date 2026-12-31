import 'package:flutter_test/flutter_test.dart';
import 'package:salam/features/nearby/presentation/home_screen.dart';

import '../../../support/pump_component.dart';

void main() {
  testWidgets('starts a new report', (tester) async {
    var reports = 0;
    await pumpComponent(tester, HomeScreen(onReport: () => reports++));

    await tester.tap(find.text('Report a problem'));
    expect(reports, 1);
  });
}
