import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opensurfer/game_screen.dart';

void main() {
  testWidgets('GameScreen displays start screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: GameScreen()));

    // Verify the start screen is shown
    expect(find.text('ENDLESS RUNNER 3D'), findsOneWidget);
    expect(find.text('START GAME'), findsOneWidget);
  });
}
