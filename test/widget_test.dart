import 'package:flutter_test/flutter_test.dart';

import 'package:golpo/main.dart';

void main() {
  testWidgets('Golpo app loads successfully', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const GolpoApp(),
    );

    expect(
      find.byType(GolpoApp),
      findsOneWidget,
    );
  });
}