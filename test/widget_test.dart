import 'package:flutter_test/flutter_test.dart';
import 'package:opensurfer/main.dart';

void main() {
  testWidgets('App launches successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const OpenSurferApp());
    expect(find.text('OpenSurfer'), findsOneWidget);
  });
}
