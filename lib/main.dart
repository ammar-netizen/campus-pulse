import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'models/event_model.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/organiser/organiser_shell.dart';
import 'screens/student/student_shell.dart';
import 'state/app_state.dart';

void main() {
  runApp(const CampusPulseApp());
}

class CampusPulseApp extends StatefulWidget {
  const CampusPulseApp({super.key});

  @override
  State<CampusPulseApp> createState() => _CampusPulseAppState();
}

class _CampusPulseAppState extends State<CampusPulseApp> {
  final AppState _appState = AppState();

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      notifier: _appState,
      child: MaterialApp(
        title: 'Campus Pulse',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(nextScreen: _AuthGate()),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    if (!state.isLoggedIn) {
      return LoginScreen(initialRole: state.activeRole);
    }
    return state.activeRole == UserRole.student
        ? const StudentShell()
        : const OrganiserShell();
  }
}
