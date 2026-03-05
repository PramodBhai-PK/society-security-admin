import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/admin_app_state.dart';
import '../models/admin_models.dart';

class EditUserScreen extends StatefulWidget {
  final ResidentUser? resident;
  final GuardUser? guard;
  final bool isResident;

  const EditUserScreen({
    super.key,
    this.resident,
    this.guard,
    required this.isResident,
  });

  @override
  State<EditUserScreen> createState() => _EditUserScreenState();
}

class _EditUserScreenState extends State<EditUserScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _mobileController;
  late TextEditingController _passwordController;
  late TextEditingController _flatController;
  late TextEditingController _employeeIdController;
  late TextEditingController _positionController;
  late TextEditingController _locationController;
  late String _shift;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final resident = widget.resident;
    final guard = widget.guard;
    _nameController = TextEditingController(
      text: resident?.name ?? guard?.name ?? '',
    );
    _emailController = TextEditingController(
      text: resident?.email ?? guard?.email ?? '',
    );
    _mobileController = TextEditingController(
      text: resident?.mobile ?? guard?.mobile ?? '',
    );
    _passwordController = TextEditingController();
    _flatController = TextEditingController(text: resident?.flat ?? '');
    _employeeIdController = TextEditingController(
      text: guard?.employeeId ?? '',
    );
    _positionController = TextEditingController(text: guard?.position ?? '');
    _locationController = TextEditingController(text: guard?.location ?? '');
    _shift = guard?.shift ?? 'morning';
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
      if (widget.isResident && widget.resident != null) {
        final resident = widget.resident!;
        final payload = <String, dynamic>{
          'name': _nameController.text.trim(),
          'email': _emailController.text.trim(),
          'mobile': _mobileController.text.trim(),
          'flat': _flatController.text.trim(),
          if (_passwordController.text.isNotEmpty)
            'password': _passwordController.text,
        };
        if (resident.id.isNotEmpty) {
          await appState.updateResidentRemote(resident.id, payload);
        } else {
          appState.updateResident(
            resident,
            resident.copyWith(
              name: _nameController.text.trim(),
              email: _emailController.text.trim(),
              mobile: _mobileController.text.trim(),
              flat: _flatController.text.trim(),
            ),
          );
        }
      } else if (!widget.isResident && widget.guard != null) {
        final guard = widget.guard!;
        final payload = <String, dynamic>{
          'name': _nameController.text.trim(),
          'employee_id': _employeeIdController.text.trim(),
          'mobile': _mobileController.text.trim(),
          'email': _emailController.text.trim().isEmpty
              ? null
              : _emailController.text.trim(),
          'position': _positionController.text.trim(),
          'location': _locationController.text.trim(),
          'shift': _shift,
          if (_passwordController.text.isNotEmpty)
            'password': _passwordController.text,
        };
        if (guard.id.isNotEmpty) {
          await appState.updateGuardRemote(guard.id, payload);
        } else {
          appState.updateGuard(
            guard,
            guard.copyWith(
              name: _nameController.text.trim(),
              email: _emailController.text.trim(),
              mobile: _mobileController.text.trim(),
              employeeId: _employeeIdController.text.trim(),
              position: _positionController.text.trim(),
              location: _locationController.text.trim(),
              shift: _shift,
            ),
          );
        }
      }
      if (!context.mounted) return;
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            '${widget.isResident ? 'Resident' : 'Guard'} updated successfully',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Update failed: $e'),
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
        title: Text('Edit ${widget.isResident ? 'Resident' : 'Guard'}'),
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
                'Password (optional)',
                'Leave blank to keep existing password',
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
                  initialValue: _shift,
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
                  onChanged: (value) => setState(() => _shift = value ?? ''),
                ),
              ],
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
                      : const Text(
                          'Update User',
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
