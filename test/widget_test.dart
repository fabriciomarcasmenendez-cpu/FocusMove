import 'package:flutter_test/flutter_test.dart';
import 'package:focus_move/main.dart';

void main() {
  testWidgets('Shows the home screen', (tester) async {
    await tester.pumpWidget(const FocusMoveApp());
    expect(find.text('FocusMove'), findsOneWidget);
    expect(find.text('Rutinas'), findsOneWidget);
  });
}
