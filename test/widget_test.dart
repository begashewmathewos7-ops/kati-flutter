import 'package:flutter_test/flutter_test.dart';

import 'package:kati_app/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const KatiApp());
    await tester.pump();

    // Verify the KATI loading screen appears
    expect(find.text('KATI'), findsOneWidget);
  });
}
