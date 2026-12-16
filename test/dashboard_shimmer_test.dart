import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learnflow/screens/student_dashboard_screen.dart';
import 'package:learnflow/widgets/dashboard/dashboard_shimmer.dart';
import 'package:shimmer/shimmer.dart';

void main() {
  void setPhoneViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(680, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('Dashboard shows shimmer skeleton initially then loads content', (
    WidgetTester tester,
  ) async {
    setPhoneViewport(tester);

    await tester.pumpWidget(const MaterialApp(home: StudentDashboardScreen()));
    await tester.pump();

    expect(find.byType(DashboardShimmer), findsOneWidget);
    expect(find.byType(Shimmer), findsWidgets);
    expect(find.text('Quick Skills Practice'), findsNothing);
    expect(find.text('Complete Assessment Now (2 Mins) →'), findsNothing);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(DashboardShimmer), findsNothing);
    expect(find.text('Quick Skills Practice'), findsOneWidget);
    expect(find.text('Complete Assessment Now (2 Mins) →'), findsOneWidget);
  });

  testWidgets('Dashboard shimmer renders cleanly in dark mode', (
    WidgetTester tester,
  ) async {
    setPhoneViewport(tester);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: const StudentDashboardScreen(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(DashboardShimmer), findsOneWidget);
    expect(find.byType(Shimmer), findsWidgets);
  });
}
