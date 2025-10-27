import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  DateTime _selectedDate = DateTime.now();
  Map<String, Map<String, bool>> _attendanceData = {};
  List<Map<String, dynamic>> _members = [];
  bool _isLoading = false;
  String _searchQuery = '';
  Map<String, dynamic>? _selectedUserReport;

  @override
  void initState() {
    super.initState();
    _fetchMembers();
  }

  Future<void> _fetchMembers() async {
    setState(() => _isLoading = true);
    try {
      final snapshot = await _firestore.collection('users').get();
      _members = snapshot.docs
          .where((doc) => doc['role'] == 'Member')
          .map((doc) => {
        'uid': doc.id,
        'name': doc['name'] ?? 'Unknown',
        'email': doc['email'] ?? 'No email',
      })
          .toList();
      _initializeAttendanceData();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to fetch members: ${e.toString()}')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _initializeAttendanceData() {
    _attendanceData.clear();
    for (var member in _members) {
      _attendanceData[member['uid']] = {
        'start': false,
        'end': false,
      };
    }
  }

  Future<void> _saveAttendance() async {
    setState(() => _isLoading = true);
    try {
      final dateKey = DateFormat('yyyy-MM-dd').format(_selectedDate);
      final batch = _firestore.batch();
      for (var entry in _attendanceData.entries) {
        final uid = entry.key;
        final attendance = entry.value;
        final docRef = _firestore
            .collection('attendance_records')
            .doc(dateKey)
            .collection('members')
            .doc(uid);
        batch.set(docRef, {
          'start': attendance['start']!,
          'end': attendance['end']!,
          'date': _selectedDate,
          'timestamp': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Attendance saved successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save attendance: ${e.toString()}')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchUserReport(String uid) async {
    setState(() => _isLoading = true);
    try {
      final snapshot = await _firestore
          .collection('attendance_records')
          .where('members.$uid', isNotEqualTo: null)
          .get();
      final report = <String, dynamic>{};
      for (var doc in snapshot.docs) {
        final data = doc.data();
        report[doc.id] = data['members'][uid];
      }
      setState(() => _selectedUserReport = {'uid': uid, 'report': report});
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to fetch report: ${e.toString()}')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _auth.signOut(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Take Attendance Button
            ElevatedButton.icon(
              icon: const Icon(Icons.calendar_today),
              label: const Text('Take Attendance'),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text('Attendance for ${DateFormat('MMM d, yyyy').format(_selectedDate)}'),
                    content: SizedBox(
                      width: double.maxFinite,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(height: 16),
                          _buildAttendanceSheet(),
                        ],
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        onPressed: _saveAttendance,
                        child: const Text('Save Record'),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            // Monthly Report Section
            const Text(
              'Monthly Reports',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              decoration: InputDecoration(
                labelText: 'Search by User ID or Name',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
            const SizedBox(height: 10),
            if (_searchQuery.isNotEmpty)
              ..._members
                  .where((member) =>
              member['uid'].contains(_searchQuery) ||
                  member['name'].toLowerCase().contains(_searchQuery.toLowerCase()))
                  .map((member) => ListTile(
                title: Text(member['name']),
                subtitle: Text(member['uid']),
                onTap: () => _fetchUserReport(member['uid']),
              ))
                  .toList(),
            if (_selectedUserReport != null)
              _buildUserReport(),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceSheet() {
    return Column(
      children: [
        const Row(
          children: [
            Expanded(flex: 1, child: Text('SL', style: TextStyle(fontWeight: FontWeight.bold))),
            Expanded(flex: 3, child: Text('Name', style: TextStyle(fontWeight: FontWeight.bold))),
            Expanded(flex: 2, child: Text('Start', style: TextStyle(fontWeight: FontWeight.bold))),
            Expanded(flex: 2, child: Text('End', style: TextStyle(fontWeight: FontWeight.bold))),
          ],
        ),
        const Divider(),
        ..._members.asMap().entries.map((entry) {
          final index = entry.key;
          final member = entry.value;
          return Row(
            children: [
              Expanded(flex: 1, child: Text('${index + 1}.')),
              Expanded(flex: 3, child: Text(member['name'])),
              Expanded(
                flex: 2,
                child: Checkbox(
                  value: _attendanceData[member['uid']]!['start'],
                  onChanged: (value) {
                    setState(() {
                      _attendanceData[member['uid']]!['start'] = value!;
                    });
                  },
                ),
              ),
              Expanded(
                flex: 2,
                child: Checkbox(
                  value: _attendanceData[member['uid']]!['end'],
                  onChanged: (value) {
                    setState(() {
                      _attendanceData[member['uid']]!['end'] = value!;
                    });
                  },
                ),
              ),
            ],
          );
        }).toList(),
      ],
    );
  }

  Widget _buildUserReport() {
    final report = _selectedUserReport!['report'] as Map<String, dynamic>;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Report for ${_members.firstWhere((m) => m['uid'] == _selectedUserReport!['uid'])['name']}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ...report.entries.map((entry) {
              final date = entry.key;
              final data = entry.value as Map<String, dynamic>;
              return ListTile(
                title: Text('Date: $date'),
                subtitle: Text('Start: ${data['start']}, End: ${data['end']}'),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}
