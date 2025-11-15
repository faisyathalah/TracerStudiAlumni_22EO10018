import 'package:flutter/material.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/alumni/alumni_dashboard.dart';
import 'screens/alumni/tracer_form_screen.dart';
import 'screens/alumni/status_alumni_screen.dart';
import 'screens/alumni/status_update_screen.dart';
import 'screens/admin/admin_dashboard.dart';
import 'screens/shared/splash_screen.dart';
import 'screens/shared/choose_login_screen.dart';

void main() {
  runApp(const TracerStudyApp());
}

class TracerStudyApp extends StatelessWidget {
  const TracerStudyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tracer Study Alumni',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF00A6FF),
        scaffoldBackgroundColor: Colors.white,
        fontFamily: 'Roboto',
      ),

      // 👇 Awal aplikasi tampil Splash dulu
      initialRoute: '/splash',

      routes: {
        '/splash': (context) => const SplashScreen(),
        '/choose-login': (context) => const ChooseLoginScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/dashboard': (context) => const DashboardAlumniScreen(),
        '/tracer-form': (context) => const TracerFormScreen(),
        '/status-alumni': (context) => const StatusAlumniScreen(),
        '/status-update': (context) => const StatusUpdateScreen(),
        '/admin-dashboard': (context) => const DashboardAdmin(),
      },
    );
  }
}
