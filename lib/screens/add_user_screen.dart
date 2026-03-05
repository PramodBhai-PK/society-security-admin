import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/admin_app_state.dart';

class AddUserScreen extends StatefulWidget {
  final bool isResident;

  const AddUserScreen({super.key, required this.isResident});

  @override
  State<AddUserScreen> createState() => _AddUserScreenState();
}

class _AddUserScreenState extends State<AddUserScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _passwordController = TextEditingController();
  final _flatController = TextEditingController();
  final _employeeIdController = TextEditingController();
  final _positionController = TextEditingController();
  final _locationController = TextEditingController();
  final _shiftController = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _shiftController.text = 'morning';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _passwordController.dispose();
    _flatController.dispose();
    _employeeIdController.dispose();
    _positionController.dispose();
    _locationController.dispose();
    _shiftController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_saving) return;
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final appState = context.read<AdminAppState>();
    try {
      final name = _nameController.text.trim();
      final email = _emailController.text.trim();
      final mobile = _mobileController.text.trim();
      final password = _passwordController.text.isEmpty
          ? (widget.isResident ? 'Resident@123' : 'Guard@123')
          : _passwordController.text;

      if (widget.isResident) {
        await appState.createResidentRemote({
          'name': name,
          'email': email,
          'mobile': mobile,
          'flat': _flatController.text.trim(),
          'password': password,
        });
      } else {
        await appState.createGuardRemote({
          'name': name,
          'employee_id': _employeeIdController.text.trim(),
          'mobile': mobile,
          'email': email.isEmpty ? null : email,
          'password': password,
          'position': _positionController.text.trim(),
          'location': _locationController.text.trim(),
          'shift': _shiftController.text.isEmpty
              ? 'morning'
              : _shiftController.text,
        });
      }

      if (!context.mounted) return;
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            '${widget.isResident ? 'Resident' : 'Guard'} created successfully',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Create failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        title: Text('Add ${widget.isResident ? 'Resident' : 'Guard'}'),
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
                _mobileController,
                'Mobile',
                'Enter mobile number',
                validator: (v) => (v == null || v.isEmpty)
                    ? 'Please enter mobile number'
                    : null,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                _passwordController,
                'Password',
                widget.isResident
                    ? 'Leave blank for default: Resident@123'
                    : 'Leave blank for default: Guard@123',
              ),
              if (widget.isResident) ...[
                const SizedBox(height: 16),
                _buildTextField(
                  _flatController,
                  'Flat Number',
                  'Enter flat number',
                  validator: (v) => (v == null || v.isEmpty)
                      ? 'Please enter flat number'
                      : null,
                ),
              ] else ...[
                const SizedBox(height: 16),
                _buildTextField(
                  _employeeIdController,
                  'Employee ID',
                  'Enter employee ID',
                  validator: (v) => (v == null || v.isEmpty)
                      ? 'Please enter employee ID'
                      : null,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  _positionController,
                  'Position',
                  'Enter position',
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Please enter position' : null,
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
                DropdownButtonFormField<String>(
                  initialValue: _shiftController.text.isEmpty
                      ? 'morning'
                      : _shiftController.text,
                  decoration: const InputDecoration(
                    labelText: 'Shift',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'morning',
                      child: Text('Morning (6AM - 2PM)'),
                    ),
                    DropdownMenuItem(
                      value: 'evening',
                      child: Text('Evening (2PM - 10PM)'),
                    ),
                    DropdownMenuItem(
                      value: 'night',
                      child: Text('Night (10PM - 6AM)'),
                    ),
                  ],
                  onChanged: (value) => setState(
                    () => _shiftController.text = value ?? 'morning',
                  ),
                ),
              ],
              const SizedBox(height: 32),
              const Text(
                'Profile Image',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(60),
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        size: 40,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () {},
                      child: const Text('Upload Image'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Add User', style: TextStyle(fontSize: 16)),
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
