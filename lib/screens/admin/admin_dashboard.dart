// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:intl/intl.dart';
// import 'package:firebase_auth/firebase_auth.dart';
//
// class AdminDashboard extends StatefulWidget {
//   const AdminDashboard({super.key});
//
//   @override
//   State<AdminDashboard> createState() => _AdminDashboardState();
// }
//
// class _AdminDashboardState extends State<AdminDashboard> {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   DateTime _selectedDate = DateTime.now();
//   Map<String, Map<String, bool>> _attendanceData = {};
//   List<Map<String, dynamic>> _members = [];
//   bool _isLoading = false;
//   String _searchQuery = '';
//   Map<String, dynamic>? _selectedUserReport;
//
//   @override
//   void initState() {
//     super.initState();
//     _fetchMembers();
//   }
//
//   Future<void> _fetchMembers() async {
//     setState(() => _isLoading = true);
//     try {
//       final snapshot = await _firestore.collection('users').get();
//       _members = snapshot.docs
//           .where((doc) => doc['role'] == 'Member')
//           .map((doc) => {
//         'uid': doc.id,
//         'name': doc['name'] ?? 'Unknown',
//         'email': doc['email'] ?? 'No email',
//       })
//           .toList();
//       _initializeAttendanceData();
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Failed to fetch members: ${e.toString()}')),
//       );
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }
//
//   void _initializeAttendanceData() {
//     _attendanceData.clear();
//     for (var member in _members) {
//       _attendanceData[member['uid']] = {
//         'start': false,
//         'end': false,
//       };
//     }
//   }
//
//   Future<void> _saveAttendance() async {
//     setState(() => _isLoading = true);
//     try {
//       final dateKey = DateFormat('yyyy-MM-dd').format(_selectedDate);
//       final batch = _firestore.batch();
//       for (var entry in _attendanceData.entries) {
//         final uid = entry.key;
//         final attendance = entry.value;
//         final docRef = _firestore
//             .collection('attendance_records')
//             .doc(dateKey)
//             .collection('members')
//             .doc(uid);
//         batch.set(docRef, {
//           'start': attendance['start']!,
//           'end': attendance['end']!,
//           'date': _selectedDate,
//           'timestamp': FieldValue.serverTimestamp(),
//         });
//       }
//       await batch.commit();
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Attendance saved successfully!')),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Failed to save attendance: ${e.toString()}')),
//       );
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }
//
//   Future<void> _fetchUserReport(String uid) async {
//     setState(() => _isLoading = true);
//     try {
//       final snapshot = await _firestore
//           .collection('attendance_records')
//           .where('members.$uid', isNotEqualTo: null)
//           .get();
//       final report = <String, dynamic>{};
//       for (var doc in snapshot.docs) {
//         final data = doc.data();
//         report[doc.id] = data['members'][uid];
//       }
//       setState(() => _selectedUserReport = {'uid': uid, 'report': report});
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Failed to fetch report: ${e.toString()}')),
//       );
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Admin Dashboard'),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.logout),
//             onPressed: () => _auth.signOut(),
//           ),
//         ],
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Take Attendance Button
//             ElevatedButton.icon(
//               icon: const Icon(Icons.calendar_today),
//               label: const Text('Take Attendance'),
//               onPressed: () {
//                 showDialog(
//                   context: context,
//                   builder: (context) => AlertDialog(
//                     title: Text('Attendance for ${DateFormat('MMM d, yyyy').format(_selectedDate)}'),
//                     content: SizedBox(
//                       width: double.maxFinite,
//                       child: Column(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           const SizedBox(height: 16),
//                           _buildAttendanceSheet(),
//                         ],
//                       ),
//                     ),
//                     actions: [
//                       TextButton(
//                         onPressed: () => Navigator.pop(context),
//                         child: const Text('Cancel'),
//                       ),
//                       ElevatedButton(
//                         onPressed: _saveAttendance,
//                         child: const Text('Save Record'),
//                       ),
//                     ],
//                   ),
//                 );
//               },
//             ),
//             const SizedBox(height: 20),
//             // Monthly Report Section
//             const Text(
//               'Monthly Reports',
//               style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 10),
//             TextField(
//               decoration: InputDecoration(
//                 labelText: 'Search by User ID or Name',
//                 prefixIcon: const Icon(Icons.search),
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//               ),
//               onChanged: (value) => setState(() => _searchQuery = value),
//             ),
//             const SizedBox(height: 10),
//             if (_searchQuery.isNotEmpty)
//               ..._members
//                   .where((member) =>
//               member['uid'].contains(_searchQuery) ||
//                   member['name'].toLowerCase().contains(_searchQuery.toLowerCase()))
//                   .map((member) => ListTile(
//                 title: Text(member['name']),
//                 subtitle: Text(member['uid']),
//                 onTap: () => _fetchUserReport(member['uid']),
//               ))
//                   .toList(),
//             if (_selectedUserReport != null)
//               _buildUserReport(),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildAttendanceSheet() {
//     return Column(
//       children: [
//         const Row(
//           children: [
//             Expanded(flex: 1, child: Text('SL', style: TextStyle(fontWeight: FontWeight.bold))),
//             Expanded(flex: 3, child: Text('Name', style: TextStyle(fontWeight: FontWeight.bold))),
//             Expanded(flex: 2, child: Text('Start', style: TextStyle(fontWeight: FontWeight.bold))),
//             Expanded(flex: 2, child: Text('End', style: TextStyle(fontWeight: FontWeight.bold))),
//           ],
//         ),
//         const Divider(),
//         ..._members.asMap().entries.map((entry) {
//           final index = entry.key;
//           final member = entry.value;
//           return Row(
//             children: [
//               Expanded(flex: 1, child: Text('${index + 1}.')),
//               Expanded(flex: 3, child: Text(member['name'])),
//               Expanded(
//                 flex: 2,
//                 child: Checkbox(
//                   value: _attendanceData[member['uid']]!['start'],
//                   onChanged: (value) {
//                     setState(() {
//                       _attendanceData[member['uid']]!['start'] = value!;
//                     });
//                   },
//                 ),
//               ),
//               Expanded(
//                 flex: 2,
//                 child: Checkbox(
//                   value: _attendanceData[member['uid']]!['end'],
//                   onChanged: (value) {
//                     setState(() {
//                       _attendanceData[member['uid']]!['end'] = value!;
//                     });
//                   },
//                 ),
//               ),
//             ],
//           );
//         }).toList(),
//       ],
//     );
//   }
//
//   Widget _buildUserReport() {
//     final report = _selectedUserReport!['report'] as Map<String, dynamic>;
//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'Report for ${_members.firstWhere((m) => m['uid'] == _selectedUserReport!['uid'])['name']}',
//               style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 10),
//             ...report.entries.map((entry) {
//               final date = entry.key;
//               final data = entry.value as Map<String, dynamic>;
//               return ListTile(
//                 title: Text('Date: $date'),
//                 subtitle: Text('Start: ${data['start']}, End: ${data['end']}'),
//               );
//             }).toList(),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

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
          .where((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return data['role'] == 'Member';
      })
          .map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return {
          'uid': doc.id,
          'name': data['name'] ?? 'Unknown Member',
          'email': data['email'] ?? 'No email',
        };
      })
          .toList();
      _initializeAttendanceData();
    } catch (e) {
      _showError('Failed to fetch members: ${e.toString()}');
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
          'userId': uid,
          'userName': _members.firstWhere((m) => m['uid'] == uid)['name'],
          'start': attendance['start']!,
          'end': attendance['end']!,
          'date': _selectedDate,
          'timestamp': FieldValue.serverTimestamp(),
          'status': _calculateAttendanceStatus(attendance),
        });
      }

      await batch.commit();
      _showSuccess('Attendance saved successfully!');
    } catch (e) {
      _showError('Failed to save attendance: ${e.toString()}');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  String _calculateAttendanceStatus(Map<String, bool> attendance) {
    if (attendance['start']! && attendance['end']!) {
      return 'Full';
    } else if (attendance['start']! || attendance['end']!) {
      return 'Partial';
    } else {
      return 'Absent';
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
      _showError('Failed to fetch report: ${e.toString()}');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: Colors.blue,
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
            // Welcome Section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 25,
                      child: Icon(Icons.manage_accounts),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome, Admin!',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Manage member attendance and reports',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Quick Stats
            const Text(
              'Quick Stats',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            StreamBuilder<QuerySnapshot>(
              stream: _firestore.collection('users').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final members = snapshot.data!.docs
                    .where((doc) => doc['role'] == 'Member')
                    .length;

                return Row(
                  children: [
                    Expanded(
                      child: Card(
                        color: Colors.blue[50],
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              const Icon(Icons.people, color: Colors.blue, size: 32),
                              const SizedBox(height: 8),
                              Text(
                                '$members',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue,
                                ),
                              ),
                              const Text('Total Members'),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Card(
                        color: Colors.green[50],
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              const Icon(Icons.calendar_today, color: Colors.green, size: 32),
                              const SizedBox(height: 8),
                              Text(
                                DateFormat('MMM dd').format(_selectedDate),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                              const Text('Today'),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 20),

            // Take Attendance Section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Take Attendance',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text('Date:'),
                        const SizedBox(width: 8),
                        Text(
                          DateFormat('MMM dd, yyyy').format(_selectedDate),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const Spacer(),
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
                                  child: _buildAttendanceSheet(),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Cancel'),
                                  ),
                                  ElevatedButton(
                                    onPressed: () {
                                      _saveAttendance();
                                      Navigator.pop(context);
                                    },
                                    child: const Text('Save Record'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Member Reports Section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Member Reports',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      decoration: InputDecoration(
                        labelText: 'Search members...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onChanged: (value) => setState(() => _searchQuery = value),
                    ),
                    const SizedBox(height: 12),
                    if (_searchQuery.isNotEmpty)
                      ..._members
                          .where((member) =>
                      member['name'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
                          member['email'].toLowerCase().contains(_searchQuery.toLowerCase()))
                          .map((member) => ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.person),
                        ),
                        title: Text(member['name']),
                        subtitle: Text(member['email']),
                        trailing: IconButton(
                          icon: const Icon(Icons.visibility),
                          onPressed: () => _fetchUserReport(member['uid']),
                        ),
                      ))
                          .toList(),
                  ],
                ),
              ),
            ),

            if (_selectedUserReport != null) ...[
              const SizedBox(height: 20),
              _buildUserReport(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceSheet() {
    return Column(
      mainAxisSize: MainAxisSize.min,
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
    final member = _members.firstWhere((m) => m['uid'] == _selectedUserReport!['uid']);

    return Card(
      color: Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Report for ${member['name']}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => _selectedUserReport = null),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...report.entries.map((entry) {
              final date = entry.key;
              final data = entry.value as Map<String, dynamic>;
              return ListTile(
                leading: const Icon(Icons.calendar_today),
                title: Text('Date: $date'),
                subtitle: Text('Status: ${data['status']}'),
                trailing: Chip(
                  label: Text(data['status']),
                  backgroundColor: data['status'] == 'Full'
                      ? Colors.green
                      : data['status'] == 'Partial'
                      ? Colors.orange
                      : Colors.red,
                  labelStyle: const TextStyle(color: Colors.white),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}