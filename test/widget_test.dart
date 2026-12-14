import 'package:attendance_tracker/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> setMobileViewport(
    WidgetTester tester, {
    Size size = const Size(360, 640),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets(
    'End-to-end flow across auth, home, class detail, mark attendance, add class, calendar, stats, and profile',
    (WidgetTester tester) async {
      await setMobileViewport(tester, size: const Size(360, 640));

      await tester.pumpWidget(const AttendanceTrackerApp());

      expect(find.text('Attendance Tracker'), findsOneWidget);

      // Splash -> LoginScreen after 2s.
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);

      // LoginScreen -> SignUpScreen -> back.
      await tester.ensureVisible(find.text('Create account'));
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();
      expect(find.text('Start tracking your attendance'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      // Continue as guest -> MainShell -> HomeScreen.
      await tester.ensureVisible(find.text('Continue as guest'));
      await tester.tap(find.text('Continue as guest'));
      await tester.pumpAndSettle();

      expect(find.text('Hi, Sok 👋'), findsOneWidget);
      expect(find.text('Mobile App Dev'), findsOneWidget);

      // Open ClassDetailScreen -> MarkAttendanceScreen -> save.
      await tester.tap(find.text('Mobile App Dev'));
      await tester.pumpAndSettle();
      expect(find.text('Session History'), findsOneWidget);
      expect(find.text('Mark Attendance'), findsOneWidget);

      await tester.tap(find.text('Mark Attendance'));
      await tester.pumpAndSettle();
      expect(find.text('Save Attendance'), findsOneWidget);

      await tester.ensureVisible(find.text('Save Attendance'));
      await tester.tap(find.text('Save Attendance'));
      await tester.pumpAndSettle();

      // Back on ClassDetailScreen, then pop to HomeScreen.
      expect(find.text('Session History'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      // Open AddClassScreen -> add a class.
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Add Class'), findsAtLeastNWidgets(1));

      await tester.enterText(
        find.byType(TextFormField).first,
        'Operating Systems',
      );
      await tester.enterText(find.byType(TextFormField).last, 'CS 320');
      await tester.ensureVisible(find.text('Add Class').last);
      await tester.tap(find.text('Add Class').last);
      await tester.pumpAndSettle();

      // Switch to CalendarScreen, StatsScreen, ProfileScreen.
      await tester.tap(find.text('Calendar'));
      await tester.pumpAndSettle();
      expect(find.text('Calendar'), findsAtLeastNWidgets(1));

      await tester.tap(find.text('Stats'));
      await tester.pumpAndSettle();
      expect(find.text('Statistics'), findsOneWidget);
      expect(find.text('By Class'), findsOneWidget);

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('sok@school.edu'), findsOneWidget);
      expect(find.text('Log out'), findsOneWidget);

      // Log out -> returns to LoginScreen.
      await tester.ensureVisible(find.text('Log out'));
      await tester.tap(find.text('Log out'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);

      expect(tester.takeException(), isNull);
    },
  );
}
