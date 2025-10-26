import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/user_model.dart';
import '../superadmin/superadmin_dashboard.dart';
import '../admin/admin_dashboard.dart';
import '../member/member_dashboard.dart';
import '../login_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  Future<UserModel?> _getUser() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    final snapshot =
    await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    if (!snapshot.exists) return null;
    return UserModel.fromMap(snapshot.data()!);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserModel?>(
      future: _getUser(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const LoginScreen();

        final user = snapshot.data!;
        if (!user.approved) {
          return const Scaffold(
            body: Center(child: Text('Waiting for approval...')),
          );
        }

        switch (user.role) {
          case 'SuperAdmin':
            return const SuperAdminDashboard();
          case 'Admin':
            return const AdminDashboard();
          case 'Member':
            return const MemberDashboard();
          default:
            return const LoginScreen();
        }
      },
    );
  }
}
