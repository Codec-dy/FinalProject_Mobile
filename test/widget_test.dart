// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/main.dart';

void main() {
  testWidgets('Landing page renders the custom DriveSense AI homepage', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('DriveSense AI'), findsOneWidget);
    expect(find.text('Understand your car.'), findsOneWidget);
    expect(find.text('Before it becomes a problem.'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
  });
}
