import 'package:flutter_test/flutter_test.dart';
import 'package:flutter20260706/main.dart';

void main() {
  testWidgets('Compile test: MathMasterApp boots', (WidgetTester tester) async {
    await tester.pumpWidget(const MathMasterApp());
    expect(find.byType(MathMasterApp), findsOneWidget);
  });
}
