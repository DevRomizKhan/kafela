import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = FirebaseFirestore.instance;

    return Scaffold(
      appBar: AppBar(title: const Text("Admin Dashboard")),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestore
            .collection('users')
            .where('role', isEqualTo: 'Member')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const CircularProgressIndicator();
          final members = snapshot.data!.docs;

          return ListView(
            children: members.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return ListTile(
                title: Text(data['email']),
                subtitle: Text(data['approved']
                    ? "Approved"
                    : "Pending approval by SuperAdmin"),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
