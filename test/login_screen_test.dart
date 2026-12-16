import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learnflow/screens/auth/login_screen.dart';
import 'package:learnflow/screens/student_dashboard_screen.dart';

void main() {
  testWidgets('Empty login submission shows validation errors without loading', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.pump();

    await tester.ensureVisible(find.text('Login'));
    await tester.tap(find.text('Login'));
    await tester.pump();

    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.byType(StudentDashboardScreen), findsNothing);
  });

  testWidgets('Valid login shows loading indicator before navigating', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(680, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.pump();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'student@example.com');
    await tester.enterText(fields.at(1), 'password123');

    await tester.ensureVisible(find.text('Login'));
    await tester.tap(find.text('Login'));
    await tester.pump();

    // Button enters loading state and disables further taps.
    expect(find.text('Login'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(
      find.byWidgetPredicate(
        (widget) => widget.runtimeType.toString().contains('StaggeredDotsWave'),
      ),
      findsOneWidget,
    );
    final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(button.onPressed, isNull);

    // Still loading before the 2-second login process completes.
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(StudentDashboardScreen), findsNothing);

    // Navigates to dashboard once the 2-second login process finishes.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(StudentDashboardScreen), findsOneWidget);
  });
}
