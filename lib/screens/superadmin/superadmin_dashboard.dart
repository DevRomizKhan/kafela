import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SuperAdminDashboard extends StatelessWidget {
  const SuperAdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = FirebaseFirestore.instance;

    return Scaffold(
      appBar: AppBar(title: const Text("Super Admin Dashboard")),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestore.collection('users').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const CircularProgressIndicator();
          final users = snapshot.data!.docs;
          return ListView(
            children: users.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return ListTile(
                title: Text("${data['email']} (${data['role']})"),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () =>
                      firestore.collection('users').doc(doc.id).delete(),
                ),
              );
            }).toList(),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Add UI for adding Admin/Member
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
