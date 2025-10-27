import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class MeetingManagementScreen extends StatefulWidget {
  const MeetingManagementScreen({super.key});

  @override
  State<MeetingManagementScreen> createState() => _MeetingManagementScreenState();
}

class _MeetingManagementScreenState extends State<MeetingManagementScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  DateTime _meetingDate = DateTime.now();
  TimeOfDay _startTime = TimeOfDay.now();
  TimeOfDay _endTime = TimeOfDay(hour: TimeOfDay.now().hour + 1, minute: TimeOfDay.now().minute);
  Map<String, Map<String, bool>> _attendanceData = {};
  List<Map<String, dynamic>> _users = [];
  bool _isLoading = false;
  final TextEditingController _meetingTitleController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  Future<void> _fetchUsers() async {
    setState(() => _isLoading = true);
    try {
      final snapshot = await _firestore.collection('users').get();
      _users = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return {
          'uid': doc.id,
          'name': data['name'] ?? 'Unknown User',
          'email': data['email'] ?? 'No email',
          'role': data['role'] ?? 'Member',
        };
      }).toList();

      _initializeAttendanceData();
    } catch (e) {
      _showError('Failed to fetch users: ${e.toString()}');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _initializeAttendanceData() {
    _attendanceData.clear();
    for (var user in _users) {
      _attendanceData[user['uid']] = {
        'start': false,
        'end': false,
      };
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _meetingDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _meetingDate) {
      setState(() => _meetingDate = picked);
    }
  }

  Future<void> _selectStartTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _startTime,
    );
    if (picked != null && picked != _startTime) {
      setState(() => _startTime = picked);
    }
  }

  Future<void> _selectEndTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _endTime,
    );
    if (picked != null && picked != _endTime) {
      setState(() => _endTime = picked);
    }
  }

  String _calculateAttendancePercentage(String uid) {
    final attendance = _attendanceData[uid]!;
    if (attendance['start']! && attendance['end']!) {
      return '100%';
    } else if (attendance['start']! || attendance['end']!) {
      return '50%';
    } else {
      return '0%';
    }
  }

  Color _getPercentageColor(String percentage) {
    switch (percentage) {
      case '100%':
        return Colors.green;
      case '50%':
        return Colors.orange;
      case '0%':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Future<void> _saveMeetingAttendance() async {
    if (_meetingTitleController.text.isEmpty) {
      _showError('Please enter a meeting title');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final meetingId = '${DateFormat('yyyy-MM-dd').format(_meetingDate)}-${_startTime.hour}${_startTime.minute}';

      // Save meeting details
      await _firestore.collection('meetings').doc(meetingId).set({
        'id': meetingId,
        'title': _meetingTitleController.text,
        'date': _meetingDate,
        'startTime': '${_startTime.hour}:${_startTime.minute.toString().padLeft(2, '0')}',
        'endTime': '${_endTime.hour}:${_endTime.minute.toString().padLeft(2, '0')}',
        'createdAt': FieldValue.serverTimestamp(),
        'totalParticipants': _users.length,
        'presentCount': _attendanceData.values.where((v) => v['start']! || v['end']!).length,
      });

      // Save attendance records
      final batch = _firestore.batch();
      for (var entry in _attendanceData.entries) {
        final uid = entry.key;
        final attendance = entry.value;
        final percentage = _calculateAttendancePercentage(uid);

        final docRef = _firestore
            .collection('meetings')
            .doc(meetingId)
            .collection('attendance')
            .doc(uid);

        batch.set(docRef, {
          'userId': uid,
          'userName': _users.firstWhere((u) => u['uid'] == uid)['name'],
          'startAttended': attendance['start']!,
          'endAttended': attendance['end']!,
          'attendancePercentage': percentage,
          'timestamp': FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();
      _showSuccess('Meeting attendance saved successfully!');
      _resetForm();
    } catch (e) {
      _showError('Failed to save meeting: ${e.toString()}');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _resetForm() {
    _meetingTitleController.clear();
    _initializeAttendanceData();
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
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Meeting Details Card
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const Text(
                    'Meeting Details',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _meetingTitleController,
                    decoration: const InputDecoration(
                      labelText: 'Meeting Title',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.title),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ListTile(
                          leading: const Icon(Icons.calendar_today),
                          title: const Text('Meeting Date'),
                          subtitle: Text(DateFormat('MMM dd, yyyy').format(_meetingDate)),
                          onTap: () => _selectDate(context),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: ListTile(
                          leading: const Icon(Icons.access_time),
                          title: const Text('Start Time'),
                          subtitle: Text(_startTime.format(context)),
                          onTap: () => _selectStartTime(context),
                        ),
                      ),
                      Expanded(
                        child: ListTile(
                          leading: const Icon(Icons.access_time),
                          title: const Text('End Time'),
                          subtitle: Text(_endTime.format(context)),
                          onTap: () => _selectEndTime(context),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Attendance Sheet
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Attendance Sheet',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Total Users: ${_users.length}',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: _buildAttendanceList(),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.save),
                        label: const Text('Save Meeting Attendance'),
                        onPressed: _saveMeetingAttendance,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reset'),
                      onPressed: _resetForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceList() {
    return ListView.builder(
      itemCount: _users.length,
      itemBuilder: (context, index) {
        final user = _users[index];
        final attendance = _attendanceData[user['uid']]!;
        final percentage = _calculateAttendancePercentage(user['uid']);

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4),
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                // User Info
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user['name'],
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user['email'],
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                      Text(
                        'Role: ${user['role']}',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),

                // Attendance Checkboxes
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Start', style: TextStyle(fontSize: 12)),
                          Checkbox(
                            value: attendance['start'],
                            onChanged: (value) {
                              setState(() {
                                _attendanceData[user['uid']]!['start'] = value!;
                              });
                            },
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('End', style: TextStyle(fontSize: 12)),
                          Checkbox(
                            value: attendance['end'],
                            onChanged: (value) {
                              setState(() {
                                _attendanceData[user['uid']]!['end'] = value!;
                              });
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Percentage Display
                Expanded(
                  flex: 1,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getPercentageColor(percentage),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      percentage,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}