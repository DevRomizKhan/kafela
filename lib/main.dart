// import 'package:flutter/material.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:kafela/screens/login_screen.dart';
// import 'package:provider/provider.dart';
// import 'firebase_options.dart';
// import 'screens/shared/auth_wrapper.dart';
// import 'screens/member/member_dashboard.dart';
// import 'screens/admin/admin_dashboard.dart';
// import 'screens/superadmin/superadmin_dashboard.dart';
// import 'services/auth_service.dart';
//
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp(
//     options: DefaultFirebaseOptions.currentPlatform,
//   );
//   runApp(const MyApp());
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MultiProvider(
//       providers: [
//         Provider<AuthService>(create: (_) => AuthService()),
//       ],
//       child: MaterialApp(
//         title: 'Kafela',
//         debugShowCheckedModeBanner: false,
//         theme: ThemeData(
//           primarySwatch: Colors.blue,
//         ),
//         initialRoute: '/login',
//         routes: {
//           '/login': (context) => const LoginScreen(),
//           '/member': (context) => const MemberDashboard(),
//           '/admin': (context) => const AdminDashboard(),
//           '/superadmin': (context) => const SuperAdminDashboard(),
//         },
//         home: const AuthWrapper(),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:kafela/screens/login_screen.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'screens/shared/auth_wrapper.dart';
import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(create: (_) => AuthService()),
      ],
      child: MaterialApp(
        title: 'Kafela Management System',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        home: const AuthWrapper(),
      ),
    );
  }
}