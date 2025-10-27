import 'package:flutter/material.dart';

class QuickActions extends StatelessWidget {
  const QuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      children: [
        _buildActionCard(
          context,
          icon: Icons.meeting_room,
          title: 'Schedule Meeting',
          color: Colors.blue,
          onTap: () {
            // Navigate to meeting scheduling
          },
        ),
        _buildActionCard(
          context,
          icon: Icons.people,
          title: 'Manage Users',
          color: Colors.green,
          onTap: () {
            // Navigate to user management
          },
        ),
        _buildActionCard(
          context,
          icon: Icons.bar_chart,
          title: 'View Reports',
          color: Colors.orange,
          onTap: () {
            // Navigate to reports
          },
        ),
        _buildActionCard(
          context,
          icon: Icons.settings,
          title: 'Settings',
          color: Colors.purple,
          onTap: () {
            // Navigate to settings
          },
        ),
      ],
    );
  }

  Widget _buildActionCard(
      BuildContext context, {
        required IconData icon,
        required String title,
        required Color color,
        required VoidCallback onTap,
      }) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}