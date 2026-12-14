import 'package:attendance_tracker/core/theme/app_theme.dart';
import 'package:attendance_tracker/features/attendance/providers/attendance_provider.dart';
import 'package:attendance_tracker/features/auth/screens/login_screen.dart';
import 'package:attendance_tracker/features/auth/screens/sign_up_screen.dart';
import 'package:attendance_tracker/features/auth/screens/splash_screen.dart';
import 'package:attendance_tracker/features/home/screens/main_shell.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const AttendanceTrackerApp());
}

/// Root widget for the Attendance Tracker student application.
class AttendanceTrackerApp extends StatefulWidget {
  const AttendanceTrackerApp({super.key});

  @override
  State<AttendanceTrackerApp> createState() => _AttendanceTrackerAppState();
}

class _AttendanceTrackerAppState extends State<AttendanceTrackerApp> {
  final AttendanceProvider _attendanceProvider = AttendanceProvider();

  @override
  void dispose() {
    _attendanceProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AttendanceScope(
      provider: _attendanceProvider,
      child: MaterialApp(
        title: 'Attendance Tracker',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: SplashScreen.routeName,
        routes: {
          SplashScreen.routeName: (_) => const SplashScreen(),
          LoginScreen.routeName: (_) => const LoginScreen(),
          SignUpScreen.routeName: (_) => const SignUpScreen(),
          MainShell.routeName: (_) => const MainShell(),
        },
      ),
    );
  }
}
