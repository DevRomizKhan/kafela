import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MemberDashboard extends StatefulWidget {
  const MemberDashboard({super.key});

  @override
  State<MemberDashboard> createState() => _MemberDashboardState();
}

class _MemberDashboardState extends State<MemberDashboard> {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  void _markAttendance(String type) async {
    await _firestore
        .collection('attendance')
        .doc(_auth.currentUser!.uid)
        .set({'status': type, 'date': DateTime.now()});
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Attendance marked as $type")));
  }

  void _markPrayer(String prayer, bool jamah) async {
    await _firestore
        .collection('prayers')
        .doc(_auth.currentUser!.uid)
        .collection('records')
        .doc(prayer)
        .set({'jamah': jamah, 'date': DateTime.now()});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Member Dashboard")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const Text("Weekly Attendance", style: TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ElevatedButton(
                    onPressed: () => _markAttendance("Full"),
                    child: const Text("Full")),
                ElevatedButton(
                    onPressed: () => _markAttendance("Partial"),
                    child: const Text("Partial")),
                ElevatedButton(
                    onPressed: () => _markAttendance("Absent"),
                    child: const Text("Absent")),
              ],
            ),
            const SizedBox(height: 24),
            const Text("Daily Prayer Check", style: TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            for (var prayer in [
              "Fajr",
              "Dhuhr",
              "Asr",
              "Maghrib",
              "Isha"
            ])
              ListTile(
                title: Text(prayer),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton(
                        onPressed: () => _markPrayer(prayer, true),
                        child: const Text("Jamah")),
                    TextButton(
                        onPressed: () => _markPrayer(prayer, false),
                        child: const Text("Home")),
                  ],
                ),
              )
          ],
        ),
      ),
    );
  }
}
