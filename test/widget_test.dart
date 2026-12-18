import 'package:flutter_test/flutter_test.dart';
import 'package:respiq/main.dart';

void main() {
  testWidgets('RespIQ cycles scenarios on button tap', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const RespiqApp());

    // Verify the first scenario is displayed.
    expect(find.text('Oxygen Delivery'), findsOneWidget);
    expect(find.text('Airway Clearance'), findsNothing);

    // Tap the button to cycle to the next scenario.
    await tester.tap(find.text('Next Scenario & Sync Widget'));
    await tester.pump();

    // Verify the second scenario is now displayed.
    expect(find.text('Oxygen Delivery'), findsNothing);
    expect(find.text('Airway Clearance'), findsOneWidget);
  });
}
