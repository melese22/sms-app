import 'package:flutter/material.dart';
import '../utils/constants.dart';
import 'attendance_screen.dart';
import 'fees_screen.dart';
import 'announcements_screen.dart';
import 'resources_screen.dart';
import 'account_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('More'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _menuItem(context, Icons.calendar_today, 'Attendance', const AttendanceScreen()),
          const Divider(),
          _menuItem(context, Icons.receipt_long, 'Fees', const FeesScreen()),
          const Divider(),
          _menuItem(context, Icons.campaign, 'Announcements', const AnnouncementsScreen()),
          const Divider(),
          _menuItem(context, Icons.folder, 'Resources', const ResourcesScreen()),
          const Divider(),
          _menuItem(context, Icons.person, 'Account', const AccountScreen()),
        ],
      ),
    );
  }

  Widget _menuItem(BuildContext context, IconData icon, String title, Widget screen) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title, style: const TextStyle(fontSize: 16)),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => screen)),
    );
  }
}
