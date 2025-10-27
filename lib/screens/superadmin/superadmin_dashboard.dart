// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
//
// class SuperAdminDashboard extends StatelessWidget {
//   const SuperAdminDashboard({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     final firestore = FirebaseFirestore.instance;
//
//     return Scaffold(
//       appBar: AppBar(title: const Text("Super Admin Dashboard")),
//       body: StreamBuilder<QuerySnapshot>(
//         stream: firestore.collection('users').snapshots(),
//         builder: (context, snapshot) {
//           if (!snapshot.hasData) return const CircularProgressIndicator();
//           final users = snapshot.data!.docs;
//           return ListView(
//             children: users.map((doc) {
//               final data = doc.data() as Map<String, dynamic>;
//               return ListTile(
//                 title: Text("${data['email']} (${data['role']})"),
//                 trailing: IconButton(
//                   icon: const Icon(Icons.delete, color: Colors.red),
//                   onPressed: () =>
//                       firestore.collection('users').doc(doc.id).delete(),
//                 ),
//               );
//             }).toList(),
//           );
//         },
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {
//           // TODO: Add UI for adding Admin/Member
//         },
//         child: const Icon(Icons.add),
//       ),
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:kafela/screens/superadmin/user_management_screen.dart';
// import 'package:kafela/widgets/quick_actions.dart';
// import 'package:kafela/widgets/stats_card.dart';
// import 'package:provider/provider.dart';
// import '../../services/auth_service.dart';
// import '../../services/database_service.dart';
// import 'meeting_management_screen.dart';
// // import 'user_management_screen.dart';
// // import 'widgets/stats_card.dart';
// // import 'widgets/quick_actions.dart';
//
// class SuperAdminDashboard extends StatefulWidget {
//   const SuperAdminDashboard({super.key});
//
//   @override
//   State<SuperAdminDashboard> createState() => _SuperAdminDashboardState();
// }
//
// class _SuperAdminDashboardState extends State<SuperAdminDashboard> {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   int _currentIndex = 0;
//
//   final List<Widget> _screens = [
//     const DashboardHome(),
//     const MeetingManagementScreen(),
//     const UserManagementScreen(),
//   ];
//
//   final List<String> _screenTitles = [
//     'Super Admin Dashboard',
//     'Meeting Management',
//     'User Management',
//   ];
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(_screenTitles[_currentIndex]),
//         backgroundColor: Colors.deepPurple,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.logout),
//             onPressed: () => _auth.signOut(),
//           ),
//         ],
//       ),
//       body: _screens[_currentIndex],
//       bottomNavigationBar: BottomNavigationBar(
//         currentIndex: _currentIndex,
//         onTap: (index) => setState(() => _currentIndex = index),
//         items: const [
//           BottomNavigationBarItem(
//             icon: Icon(Icons.dashboard),
//             label: 'Dashboard',
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.meeting_room),
//             label: 'Meetings',
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.people),
//             label: 'Users',
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class DashboardHome extends StatelessWidget {
//   const DashboardHome({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     final databaseService = DatabaseService();
//
//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Welcome Section
//           Card(
//             child: Padding(
//               padding: const EdgeInsets.all(20),
//               child: Row(
//                 children: [
//                   const CircleAvatar(
//                     radius: 30,
//                     child: Icon(Icons.person, size: 30),
//                   ),
//                   const SizedBox(width: 16),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'Welcome, Super Admin!',
//                           style: Theme.of(context).textTheme.headlineSmall,
//                         ),
//                         const SizedBox(height: 4),
//                         Text(
//                           'Manage your organization efficiently',
//                           style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                             color: Colors.grey[600],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//
//           const SizedBox(height: 20),
//
//           // Statistics Section
//           Text(
//             'Overview',
//             style: Theme.of(context).textTheme.headlineSmall,
//           ),
//           const SizedBox(height: 16),
//
//           FutureBuilder<Map<String, dynamic>>(
//             future: _getDashboardStats(databaseService),
//             builder: (context, snapshot) {
//               if (snapshot.connectionState == ConnectionState.waiting) {
//                 return const Center(child: CircularProgressIndicator());
//               }
//
//               final stats = snapshot.data ?? {};
//               return GridView.count(
//                 shrinkWrap: true,
//                 physics: const NeverScrollableScrollPhysics(),
//                 crossAxisCount: 2,
//                 crossAxisSpacing: 16,
//                 mainAxisSpacing: 16,
//                 children: [
//                   StatsCard(
//                     title: 'Total Users',
//                     value: stats['totalUsers']?.toString() ?? '0',
//                     icon: Icons.people,
//                     color: Colors.blue,
//                   ),
//                   StatsCard(
//                     title: 'Total Meetings',
//                     value: stats['totalMeetings']?.toString() ?? '0',
//                     icon: Icons.meeting_room,
//                     color: Colors.green,
//                   ),
//                   StatsCard(
//                     title: 'Super Admins',
//                     value: stats['superAdmins']?.toString() ?? '0',
//                     icon: Icons.admin_panel_settings,
//                     color: Colors.purple,
//                   ),
//                   StatsCard(
//                     title: 'Admins',
//                     value: stats['admins']?.toString() ?? '0',
//                     icon: Icons.manage_accounts,
//                     color: Colors.orange,
//                   ),
//                 ],
//               );
//             },
//           ),
//
//           const SizedBox(height: 20),
//
//           // Quick Actions
//           Text(
//             'Quick Actions',
//             style: Theme.of(context).textTheme.headlineSmall,
//           ),
//           const SizedBox(height: 16),
//
//           const QuickActions(),
//
//           const SizedBox(height: 20),
//
//           // Recent Activity
//           Card(
//             child: Padding(
//               padding: const EdgeInsets.all(16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'Recent Activity',
//                     style: Theme.of(context).textTheme.headlineSmall,
//                   ),
//                   const SizedBox(height: 16),
//                   _buildRecentActivity(),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Future<Map<String, dynamic>> _getDashboardStats(
//       DatabaseService databaseService) async {
//     final totalUsers = await databaseService.getTotalUsers();
//     final totalMeetings = await databaseService.getTotalMeetings();
//     final roles = await databaseService.getUsersByRole();
//
//     return {
//       'totalUsers': totalUsers,
//       'totalMeetings': totalMeetings,
//       'superAdmins': roles['SuperAdmin'] ?? 0,
//       'admins': roles['Admin'] ?? 0,
//       'members': roles['Member'] ?? 0,
//     };
//   }
//
//   Widget _buildRecentActivity() {
//     return StreamBuilder<QuerySnapshot>(
//       stream: _firestore.collection('meetings')
//           .orderBy('date', descending: true)
//           .limit(5)
//           .snapshots(),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) {
//           return const Center(child: CircularProgressIndicator());
//         }
//
//         final meetings = snapshot.data!.docs;
//
//         if (meetings.isEmpty) {
//           return const Text('No recent meetings');
//         }
//
//         return Column(
//           children: meetings.map((doc) {
//             final data = doc.data() as Map<String, dynamic>;
//             return ListTile(
//               leading: const Icon(Icons.meeting_room),
//               title: Text(data['title'] ?? 'Meeting'),
//               subtitle: Text('Date: ${_formatDate(data['date'])}'),
//               trailing: const Icon(Icons.arrow_forward_ios, size: 16),
//             );
//           }).toList(),
//         );
//       },
//     );
//   }
//
//   String _formatDate(dynamic date) {
//     if (date is Timestamp) {
//       return date.toDate().toString().split(' ')[0];
//     }
//     return 'Unknown';
//   }
// }

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:kafela/widgets/quick_actions.dart';
import 'package:kafela/widgets/stats_card.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';
import 'add_user_screen.dart';
import 'meeting_management_screen.dart';
import 'user_management_screen.dart';
// import 'widgets/stats_card.dart';
// import 'widgets/quick_actions.dart';

class SuperAdminDashboard extends StatefulWidget {
  const SuperAdminDashboard({super.key});

  @override
  State<SuperAdminDashboard> createState() => _SuperAdminDashboardState();
}

class _SuperAdminDashboardState extends State<SuperAdminDashboard> {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance; // ADD THIS LINE
  final FirebaseAuth _auth = FirebaseAuth.instance;
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DashboardHome(),
    const MeetingManagementScreen(),
    const UserManagementScreen(),
    const AddUserScreen(),
  ];

  final List<String> _screenTitles = [
    'Super Admin Dashboard',
    'Meeting Management',
    'User Management',
    'Add Admin/Member',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_screenTitles[_currentIndex]),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _auth.signOut(),
          ),
        ],
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.dashboard),
              label: 'Dashboard',
              backgroundColor: Colors.deepPurple),
          BottomNavigationBarItem(
              icon: Icon(Icons.meeting_room),
              label: 'Meetings',
              backgroundColor: Colors.deepPurple),
          BottomNavigationBarItem(
              icon: Icon(Icons.people),
              label: 'Users',
              backgroundColor: Colors.deepPurple),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_add),
              label: 'Add User',
              backgroundColor: Colors.deepPurple),
        ],
      ),
    );
  }
}

class DashboardHome extends StatelessWidget {
  const DashboardHome({super.key});

  @override
  Widget build(BuildContext context) {
    final databaseService = DatabaseService();
    final FirebaseFirestore _firestore =
        FirebaseFirestore.instance; // ADD THIS LINE

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    child: Icon(Icons.person, size: 30),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome, Super Admin!',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Manage your organization efficiently',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Statistics Section
          Text(
            'Overview',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),

          FutureBuilder<Map<String, dynamic>>(
            future: _getDashboardStats(databaseService),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final stats = snapshot.data ?? {};
              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  StatsCard(
                    title: 'Total Users',
                    value: stats['totalUsers']?.toString() ?? '0',
                    icon: Icons.people,
                    color: Colors.blue,
                  ),
                  StatsCard(
                    title: 'Total Meetings',
                    value: stats['totalMeetings']?.toString() ?? '0',
                    icon: Icons.meeting_room,
                    color: Colors.green,
                  ),
                  StatsCard(
                    title: 'Super Admins',
                    value: stats['superAdmins']?.toString() ?? '0',
                    icon: Icons.admin_panel_settings,
                    color: Colors.purple,
                  ),
                  StatsCard(
                    title: 'Admins',
                    value: stats['admins']?.toString() ?? '0',
                    icon: Icons.manage_accounts,
                    color: Colors.orange,
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 20),

          // Quick Actions
          Text(
            'Quick Actions',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),

          const QuickActions(),

          const SizedBox(height: 20),

          // Recent Activity
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Recent Activity',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  _buildRecentActivity(
                      _firestore), // PASS _firestore AS PARAMETER
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<Map<String, dynamic>> _getDashboardStats(
      DatabaseService databaseService) async {
    final totalUsers = await databaseService.getTotalUsers();
    final totalMeetings = await databaseService.getTotalMeetings();
    final roles = await databaseService.getUsersByRole();

    return {
      'totalUsers': totalUsers,
      'totalMeetings': totalMeetings,
      'superAdmins': roles['SuperAdmin'] ?? 0,
      'admins': roles['Admin'] ?? 0,
      'members': roles['Member'] ?? 0,
    };
  }

  Widget _buildRecentActivity(FirebaseFirestore firestore) {
    // ADD PARAMETER
    return StreamBuilder<QuerySnapshot>(
      stream: firestore
          .collection('meetings') // USE THE PASSED firestore INSTANCE
          .orderBy('createdAt', descending: true)
          .limit(5)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final meetings = snapshot.data!.docs;

        if (meetings.isEmpty) {
          return const Text('No recent meetings');
        }

        return Column(
          children: meetings.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return ListTile(
              leading: const Icon(Icons.meeting_room),
              title: Text(data['title'] ?? 'Meeting'),
              subtitle: Text('Date: ${_formatDate(data['date'])}'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            );
          }).toList(),
        );
      },
    );
  }

  String _formatDate(dynamic date) {
    if (date is Timestamp) {
      return date.toDate().toString().split(' ')[0];
    }
    return 'Unknown';
  }
}
