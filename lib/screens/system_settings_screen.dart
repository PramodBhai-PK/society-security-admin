import 'package:flutter/material.dart';

class SystemSettingsScreen extends StatefulWidget {
  const SystemSettingsScreen({super.key});

  @override
  State<SystemSettingsScreen> createState() => _SystemSettingsScreenState();
}

class _SystemSettingsScreenState extends State<SystemSettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        title: const Text('System Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Society Information', Icons.business),
            const SizedBox(height: 16),
            _buildSettingItem('Society Name', 'Sunshine Apartments', () {}),
            _buildSettingItem('Address', '123 Main Street, City', () {}),
            _buildSettingItem('Contact Number', '+91 9876543210', () {}),
            const SizedBox(height: 24),
            _buildSectionHeader('Gate Configuration', Icons.gite),
            const SizedBox(height: 16),
            _buildSettingItem('Main Gate', 'Active', () {}),
            _buildSettingItem('Back Gate', 'Active', () {}),
            _buildSettingItem('Parking Gate', 'Inactive', () {}),
            const SizedBox(height: 24),
            _buildSectionHeader('Pass Settings', Icons.badge),
            const SizedBox(height: 16),
            _buildSettingItem('Guest Pass Duration', '4 hours', () {}),
            _buildSettingItem('Delivery Pass Duration', '2 hours', () {}),
            _buildSettingItem('Service Pass Duration', '6 hours', () {}),
            const SizedBox(height: 24),
            _buildSectionHeader('Notification Settings', Icons.notifications),
            const SizedBox(height: 16),
            _buildSettingItem('Visitor Check-in', 'Enabled', () {}),
            _buildSettingItem('Visitor Check-out', 'Enabled', () {}),
            _buildSettingItem('Pass Expiry', 'Enabled', () {}),
            const SizedBox(height: 24),
            _buildSectionHeader('Security Settings', Icons.security),
            const SizedBox(height: 16),
            _buildSettingItem('Two-Factor Authentication', 'Enabled', () {}),
            _buildSettingItem('Session Timeout', '30 minutes', () {}),
            _buildSettingItem('Blacklist Management', 'Manage', () {}),
            const SizedBox(height: 24),
            _buildSectionHeader('System Maintenance', Icons.settings),
            const SizedBox(height: 16),
            _buildSettingItem(
              'Data Backup',
              'Last backup: Yesterday at 11:30 PM',
              () {},
            ),
            _buildSettingItem('Database Cleanup', 'Run now', () {}),
            _buildSettingItem('System Logs', 'View', () {}),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.purple, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF212121),
          ),
        ),
      ],
    );
  }

  Widget _buildSettingItem(String title, String value, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        title: Text(title),
        subtitle: Text(value),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
