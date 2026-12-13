// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/main.dart';
import 'package:mobile/services/router.dart';

void main() {
  testWidgets('Landing page renders the custom DriveSense AI homepage', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('DriveSense AI'), findsOneWidget);
    expect(find.text('Understand your car.'), findsOneWidget);
    expect(find.text('Before it becomes a problem.'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
  });

  testWidgets('Predictive cards open the shared details page for that system', (
    WidgetTester tester,
  ) async {
    router.go('/predictive_maintenance');
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Engine Health'), findsOneWidget);
    expect(find.text('85%'), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);

    await tester.tap(find.text('Engine Health'));
    await tester.pumpAndSettle();

    expect(find.text('What this condition means'), findsOneWidget);
    expect(find.text('Recommended checks'), findsOneWidget);
    expect(
      find.text(
        'Good means no concerning engine condition is currently indicated. Keep an eye out for new warning lights, unusual sounds, or changes in performance.',
      ),
      findsOneWidget,
    );
  });
}
