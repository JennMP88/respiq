import 'package:flutter_test/flutter_test.dart';
import 'package:respiq/main.dart';

void main() {
  testWidgets('RespIQ displays question and updates daily count on correct tap',
      (WidgetTester tester) async {
    await tester.pumpWidget(const RespiqApp());
    await tester.pump();

    expect(find.text('QUESTION OF THE DAY'), findsOneWidget);
    expect(find.text('0 today'), findsOneWidget);
    expect(find.text('CO₂ rebreathing'), findsOneWidget);

    await tester.tap(find.text('CO₂ rebreathing'));
    await tester.pump();

    expect(find.text('1 today'), findsOneWidget);

    final nextButton = find.text('Next Question');
    await tester.ensureVisible(nextButton);
    await tester.pumpAndSettle();
    await tester.tap(nextButton);
    await tester.pump();

    expect(find.text('Aerobika'), findsOneWidget);
  });
}
