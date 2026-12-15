import 'package:attendance_tracker/core/theme/app_theme.dart';
import 'package:attendance_tracker/features/attendance/providers/attendance_provider.dart';
import 'package:attendance_tracker/features/auth/screens/forgot_password_screen.dart';
import 'package:attendance_tracker/features/auth/screens/login_screen.dart';
import 'package:attendance_tracker/features/auth/screens/sign_up_screen.dart';
import 'package:attendance_tracker/features/auth/screens/splash_screen.dart';
import 'package:attendance_tracker/features/home/screens/main_shell.dart';
import 'package:attendance_tracker/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const AttendanceTrackerApp());
}

class _NoStretchScrollBehavior extends MaterialScrollBehavior {
  const _NoStretchScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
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
      child: ListenableBuilder(
        listenable: _attendanceProvider,
        builder: (context, _) {
          return MaterialApp(
            title: 'Attendance Tracker',
            debugShowCheckedModeBanner: false,
            scrollBehavior: const _NoStretchScrollBehavior(),
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode:
                _attendanceProvider.darkMode ? ThemeMode.dark : ThemeMode.light,
            initialRoute: SplashScreen.routeName,
            routes: {
              SplashScreen.routeName: (_) => const SplashScreen(),
              LoginScreen.routeName: (_) => const LoginScreen(),
              SignUpScreen.routeName: (_) => const SignUpScreen(),
              ForgotPasswordScreen.routeName: (_) =>
                  const ForgotPasswordScreen(),
              MainShell.routeName: (_) => const MainShell(),
            },
          );
        },
      ),
    );
  }
}
