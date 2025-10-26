import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:kafela/screens/admin/admin_dashboard.dart';
import 'package:kafela/screens/member/member_dashboard.dart';
import 'package:kafela/screens/superadmin/superadmin_dashboard.dart';
import 'screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Role-Based System',
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginScreen(),
        '/SuperAdminDashboard': (context) => const SuperAdminDashboard(),
        '/AdminDashboard': (context) => const AdminDashboard(),
        '/MemberDashboard': (context) => const MemberDashboard(),
      },
    );
  }
}
