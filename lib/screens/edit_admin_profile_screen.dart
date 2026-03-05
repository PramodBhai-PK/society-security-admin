import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/admin_app_state.dart';
import '../models/admin_models.dart';

class EditAdminProfileScreen extends StatefulWidget {
  final AdminUser? admin;

  const EditAdminProfileScreen({super.key, this.admin});

  @override
  State<EditAdminProfileScreen> createState() => _EditAdminProfileScreenState();
}

class _EditAdminProfileScreenState extends State<EditAdminProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late AdminUser _editingAdmin;
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _locationController;
  late TextEditingController _workingHoursController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final fallback =
        context.read<AdminAppState>().admin ??
        AdminUser(
          name: 'Admin User',
          email: 'admin@gatepass.com',
          role: 'Super Admin',
          profileImage: AdminAppState.avatarUrlForName('Admin User'),
          phone: '+91 9876543210',
          location: 'Admin Office',
          workingHours: '9:00 AM - 6:00 PM',
        );
    _editingAdmin = widget.admin ?? fallback;
    _nameController = TextEditingController(text: _editingAdmin.name);
    _emailController = TextEditingController(text: _editingAdmin.email);
    _phoneController = TextEditingController(
      text: _editingAdmin.phone.isEmpty
          ? '+91 9876543210'
          : _editingAdmin.phone,
    );
    _locationController = TextEditingController(
      text: _editingAdmin.location.isEmpty
          ? 'Admin Office'
          : _editingAdmin.location,
    );
    _workingHoursController = TextEditingController(
      text: _editingAdmin.workingHours.isEmpty
          ? '9:00 AM - 6:00 PM'
          : _editingAdmin.workingHours,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    _workingHoursController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        title: const Text('Edit Profile'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField(
                _nameController,
                'Name',
                'Enter full name',
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Please enter name' : null,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                _emailController,
                'Email',
                'Enter email address',
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Please enter email' : null,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                _phoneController,
                'Phone',
                'Enter phone number',
                validator: (v) => (v == null || v.isEmpty)
                    ? 'Please enter phone number'
                    : null,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                _locationController,
                'Location',
                'Enter location',
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Please enter location' : null,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                _workingHoursController,
                'Working Hours',
                'Enter working hours',
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving
                      ? null
                      : () async {
                          if (!_formKey.currentState!.validate()) return;
                          setState(() => _saving = true);
                          final payload = {
                            'name': _nameController.text.trim(),
                            'email': _emailController.text.trim(),
                            'phone': _phoneController.text.trim(),
                            'location': _locationController.text.trim(),
                            'working_hours': _workingHoursController.text
                                .trim(),
                          };
                          final localUpdated = _editingAdmin.copyWith(
                            name: _nameController.text.trim(),
                            email: _emailController.text.trim(),
                            phone: _phoneController.text.trim(),
                            location: _locationController.text.trim(),
                            workingHours: _workingHoursController.text.trim(),
                          );
                          final messenger = ScaffoldMessenger.of(context);
                          try {
                            final res = await context
                                .read<AdminAppState>()
                                .updateAdminProfileRemote(
                                  payload,
                                  localFallback: localUpdated,
                                );
                            if (!context.mounted) return;
                            if (res == null) {
                              messenger.showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Profile updated locally only. Backend does not expose a profile update route.',
                                  ),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              return;
                            }
                            if (!context.mounted) return;
                            Navigator.pop(context);
                            messenger.showSnackBar(
                              const SnackBar(
                                content: Text('Profile updated successfully'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } catch (e) {
                            if (!context.mounted) return;
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text('Update failed: $e'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          } finally {
                            if (mounted) setState(() => _saving = false);
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text(
                    'Update Profile',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    String hint, {
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            border: const OutlineInputBorder(),
          ),
        ),
      ],
    );
  }
}
