import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/admin_app_state.dart';
import 'edit_admin_profile_screen.dart';

class AdminProfileScreen extends StatelessWidget {
  const AdminProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminAppState>().admin;

    if (admin == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        title: const Text('Admin Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => EditAdminProfileScreen(admin: admin),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundImage: admin.profileImage.isNotEmpty
                        ? NetworkImage(admin.profileImage)
                        : null,
                    backgroundColor: admin.profileImage.isEmpty
                        ? Colors.purple
                        : null,
                    child: admin.profileImage.isEmpty
                        ? const Icon(
                            Icons.person,
                            size: 48,
                            color: Colors.white,
                          )
                        : null,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    admin.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.purple.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      admin.role,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.purple,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            _buildProfileItem(Icons.email, 'Email', admin.email),
            _buildProfileItem(
              Icons.phone,
              'Phone',
              admin.phone.isEmpty ? 'Not set' : admin.phone,
            ),
            _buildProfileItem(
              Icons.location_on,
              'Location',
              admin.location.isEmpty ? 'Not set' : admin.location,
            ),
            _buildProfileItem(
              Icons.schedule,
              'Working Hours',
              admin.workingHours.isEmpty ? 'Not set' : admin.workingHours,
              isLast: true,
            ),
            const SizedBox(height: 32),
            const Text(
              'Settings',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildSettingItem(Icons.notifications, 'Notifications', () {}),
            _buildSettingItem(Icons.lock, 'Privacy & Security', () {}),
            _buildSettingItem(Icons.help, 'Help & Support', () {}),
            _buildSettingItem(Icons.info, 'About', () {}),
            _buildSettingItem(
              Icons.logout,
              'Logout',
              () => context.read<AdminAppState>().logout(),
              isDestructive: true,
              isLast: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileItem(
    IconData icon,
    String label,
    String value, {
    bool isLast = false,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Icon(icon, color: Colors.purple),
              const SizedBox(width: 16),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF212121),
                ),
              ),
              const Spacer(),
              Text(value, style: const TextStyle(fontSize: 16)),
            ],
          ),
        ),
        if (!isLast) const Divider(),
      ],
    );
  }

  Widget _buildSettingItem(
    IconData icon,
    String label,
    VoidCallback onTap, {
    bool isDestructive = false,
    bool isLast = false,
  }) {
    return Column(
      children: [
        ListTile(
          leading: Icon(
            icon,
            color: isDestructive ? Colors.red : Colors.purple,
          ),
          title: Text(label),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
        if (!isLast) const Divider(),
      ],
    );
  }
}
