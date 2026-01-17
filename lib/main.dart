import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

// Import Screens
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/alumni/alumni_dashboard.dart';
import 'screens/admin/admin_dashboard.dart';
import 'screens/shared/choose_login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const TracerStudyApp());
}

class TracerStudyApp extends StatelessWidget {
  const TracerStudyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tracer Study UNUGHA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF00A6FF),
        useMaterial3: true,
      ),

      // Langsung ke AuthWrapper sebagai pintu masuk
      home: const AuthWrapper(),

      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/choose-login': (context) => const ChooseLoginScreen(),
        '/dashboard': (context) => const DashboardAlumniScreen(),
        '/admin-dashboard': (context) => const DashboardAdmin(),
      },
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // 1. Loading saat cek koneksi Firebase
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // 2. Jika user BELUM login, arahkan ke Choose Role
        if (!snapshot.hasData) {
          return const ChooseLoginScreen();
        }

        // 3. Jika user SUDAH login, cek Role di Firestore
        return FutureBuilder<DocumentSnapshot>(
          future:
              FirebaseFirestore.instance
                  .collection('users')
                  .doc(snapshot.data!.uid)
                  .get(),
          builder: (context, roleSnapshot) {
            if (roleSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            // Jika data user tidak ditemukan (error data)
            if (!roleSnapshot.hasData || !roleSnapshot.data!.exists) {
              return const ChooseLoginScreen();
            }

            final role = roleSnapshot.data!['role'];

            // Arahkan ke Dashboard yang sesuai
            if (role == 'admin') {
              return const DashboardAdmin();
            } else {
              return const DashboardAlumniScreen();
            }
          },
        );
      },
    );
  }
}
