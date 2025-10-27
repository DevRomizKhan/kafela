import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:kafela/screens/superadmin/user_reports_screen.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final List<String> _roles = ['Member', 'Admin']; // Removed 'SuperAdmin'
  bool _isLoading = false;
  String _searchQuery = '';
  String _selectedRoleFilter = 'All'; // Default filter

  Future<void> _updateUserRole(String uid, String newRole) async {
    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      await authService.updateUserRole(uid, newRole);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('User role updated to $newRole'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update role: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'Admin':
        return Colors.blue;
      case 'Member':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _getRoleIcon(String role) {
    switch (role) {
      case 'Admin':
        return Icons.manage_accounts;
      case 'Member':
        return Icons.person;
      default:
        return Icons.person;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Search and Filter Section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    decoration: InputDecoration(
                      labelText: 'Search users...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onChanged: (value) => setState(() => _searchQuery = value),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text('Filter by role:'),
                      const SizedBox(width: 12),
                      DropdownButton<String>(
                        value: _selectedRoleFilter,
                        items: ['All', ..._roles].map((String role) {
                          return DropdownMenuItem<String>(
                            value: role,
                            child: Text(role),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedRoleFilter = newValue!;
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Users List Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'User Management',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              StreamBuilder<QuerySnapshot>(
                stream: _firestore.collection('users').snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Text('Loading...');
                  }
                  final users = snapshot.data!.docs.where((doc) {
                    final role = doc['role'] as String? ?? 'Member';
                    return role != 'SuperAdmin'; // Exclude super admins
                  }).toList();
                  final roleCounts = {'Admin': 0, 'Member': 0};
                  for (var doc in users) {
                    final role = doc['role'] as String? ?? 'Member';
                    roleCounts[role] = (roleCounts[role] ?? 0) + 1;
                  }
                  return Text(
                    'Total: ${users.length} users',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Users List
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore.collection('users').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final users = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final role = data['role'] as String? ?? 'Member';
                  final email = data['email']?.toString().toLowerCase() ?? '';
                  final name = data['name']?.toString().toLowerCase() ?? '';
                  final query = _searchQuery.toLowerCase();
                  final matchesSearch = email.contains(query) || name.contains(query);
                  final matchesRole = _selectedRoleFilter == 'All' || role == _selectedRoleFilter;
                  return role != 'SuperAdmin' && matchesSearch && matchesRole; // Exclude super admins
                }).toList();
                if (users.isEmpty) {
                  return const Center(
                    child: Text(
                      'No users found',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final doc = users[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final role = data['role'] ?? 'Member';
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      elevation: 2,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _getRoleColor(role),
                          child: Icon(
                            _getRoleIcon(role),
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          data['name'] ?? 'Unknown User',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(data['email'] ?? 'No email'),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getRoleColor(role).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    role,
                                    style: TextStyle(
                                      color: _getRoleColor(role),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.analytics, color: Colors.blue),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => UserReportsScreen(
                                      userId: doc.id,
                                      userName: data['name'] ?? 'Unknown User',
                                    ),
                                  ),
                                );
                              },
                              tooltip: 'View Reports',
                            ),
                            const SizedBox(width: 8),
                            DropdownButton<String>(
                              value: role,
                              items: _roles.map((String role) {
                                return DropdownMenuItem<String>(
                                  value: role,
                                  child: Row(
                                    children: [
                                      Icon(
                                        _getRoleIcon(role),
                                        color: _getRoleColor(role),
                                        size: 16,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(role),
                                    ],
                                  ),
                                );
                              }).toList(),
                              onChanged: (String? newRole) {
                                if (newRole != null) {
                                  _updateUserRole(doc.id, newRole);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
