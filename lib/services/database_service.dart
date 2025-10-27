import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // User Management
  Stream<QuerySnapshot> getUsersStream() {
    return _firestore.collection('users').snapshots();
  }

  Future<void> updateUserRole(String userId, String newRole) async {
    await _firestore.collection('users').doc(userId).update({
      'role': newRole,
    });
  }

  // Meeting Management
  Future<void> createMeeting(Map<String, dynamic> meetingData) async {
    await _firestore.collection('meetings').add(meetingData);
  }

  Stream<QuerySnapshot> getMeetingsStream() {
    return _firestore.collection('meetings')
        .orderBy('date', descending: true)
        .snapshots();
  }

  // Attendance Management
  Future<void> saveAttendance(
      String meetingId, Map<String, dynamic> attendanceData) async {
    await _firestore
        .collection('meetings')
        .doc(meetingId)
        .collection('attendance')
        .add(attendanceData);
  }

  // Statistics
  Future<int> getTotalUsers() async {
    final snapshot = await _firestore.collection('users').get();
    return snapshot.size;
  }

  Future<int> getTotalMeetings() async {
    final snapshot = await _firestore.collection('meetings').get();
    return snapshot.size;
  }

  Future<Map<String, int>> getUsersByRole() async {
    final snapshot = await _firestore.collection('users').get();
    final roles = {'SuperAdmin': 0, 'Admin': 0, 'Member': 0};

    for (var doc in snapshot.docs) {
      final role = doc['role'] as String? ?? 'Member';
      roles[role] = (roles[role] ?? 0) + 1;
    }

    return roles;
  }
}