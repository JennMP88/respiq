import 'package:flutter_test/flutter_test.dart';
import 'package:respiq/main.dart';

void main() {
  testWidgets('RespIQ displays question and reveals rationale on tap', (WidgetTester tester) async {
    await tester.pumpWidget(const RespiqApp());

    // Verify initial question renders.
    expect(find.text('QUESTION OF THE DAY'), findsOneWidget);
    expect(find.text('CO₂ rebreathing'), findsOneWidget);
    expect(find.text('Next Question'), findsNothing);

    // Tap the correct answer.
    await tester.tap(find.text('CO₂ rebreathing'));
    await tester.pump();

    // Verify feedback and Next Question button appear.
    expect(find.text('Next Question'), findsOneWidget);

    // Tap Next Question to advance.
    await tester.tap(find.text('Next Question'));
    await tester.pump();

    expect(find.text('Aerobika'), findsOneWidget);
  });
}
