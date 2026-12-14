import 'package:flutter_test/flutter_test.dart';

import 'package:manage_my_site/app/app.dart';

void main() {
  testWidgets('Manage My Site app starts successfully', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ManageMySiteApp());

    // Allow the initial frame and startup initialization to render.
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(ManageMySiteApp), findsOneWidget);
  });
}
