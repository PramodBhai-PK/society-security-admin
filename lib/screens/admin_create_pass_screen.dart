import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/admin_app_state.dart';

class AdminCreatePassScreen extends StatefulWidget {
  const AdminCreatePassScreen({super.key});

  @override
  State<AdminCreatePassScreen> createState() => _AdminCreatePassScreenState();
}

class _AdminCreatePassScreenState extends State<AdminCreatePassScreen> {
  final _formKey = GlobalKey<FormState>();
  final _visitorNameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _vehicleController = TextEditingController();
  String _purpose = 'Guest';
  DateTime _visitDate = DateTime.now();
  TimeOfDay _entryTime = TimeOfDay.now();
  TimeOfDay _exitTime = TimeOfDay.now();
  String? _residentId;
  String? _guardId;
  bool _saving = false;

  @override
  void dispose() {
    _visitorNameController.dispose();
    _mobileController.dispose();
    _vehicleController.dispose();
    super.dispose();
  }

  String _fmtDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _fmtTime(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AdminAppState>();
    final residents = appState.residents;
    final guards = appState.guards;

    _residentId ??= residents.isNotEmpty ? residents.first.id : null;
    _guardId ??= guards.isNotEmpty ? guards.first.id : null;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        title: const Text('Create Gate Pass'),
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
              _buildSectionHeader('Visitor Details', Icons.person),
              const SizedBox(height: 16),
              _buildTextField(
                _visitorNameController,
                'Visitor Name',
                'Enter full name',
                validator: (v) => (v == null || v.isEmpty)
                    ? 'Please enter visitor name'
                    : null,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                _mobileController,
                'Mobile Number',
                'Enter mobile number',
                validator: (v) => (v == null || v.isEmpty)
                    ? 'Please enter mobile number'
                    : null,
              ),
              const SizedBox(height: 16),
              _buildDropdownField(
                'Purpose of Visit',
                _purpose,
                [
                  'Guest',
                  'Delivery',
                  'Service Provider',
                  'Contractor',
                  'Other',
                ],
                (value) => setState(() => _purpose = value!),
              ),
              const SizedBox(height: 16),
              _buildTextField(
                _vehicleController,
                'Vehicle Number',
                'DL-01-AB-1234 (Optional)',
              ),
              const SizedBox(height: 24),
              _buildSectionHeader('Visit Details', Icons.home),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _residentId,
                decoration: const InputDecoration(
                  labelText: 'Resident',
                  border: OutlineInputBorder(),
                ),
                items: residents
                    .map(
                      (r) => DropdownMenuItem(
                        value: r.id,
                        child: Text('${r.name} (Flat ${r.flat})'),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _residentId = value),
                validator: (value) => (value == null || value.isEmpty)
                    ? 'Please select a resident'
                    : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _guardId,
                decoration: const InputDecoration(
                  labelText: 'Assign Guard (optional)',
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem<String>(
                    value: '',
                    child: Text('Unassigned'),
                  ),
                  ...guards.map(
                    (g) => DropdownMenuItem(
                      value: g.id,
                      child: Text('${g.name} (${g.shift})'),
                    ),
                  ),
                ],
                onChanged: (value) => setState(
                  () => _guardId = (value == null || value.isEmpty)
                      ? null
                      : value,
                ),
              ),
              const SizedBox(height: 16),
              _buildDateField('Visit Date', _visitDate, () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _visitDate,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 30)),
                );
                if (picked != null && picked != _visitDate) {
                  setState(() => _visitDate = picked);
                }
              }),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildTimeField('Entry Time', _entryTime, () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: _entryTime,
                      );
                      if (picked != null && picked != _entryTime) {
                        setState(() => _entryTime = picked);
                      }
                    }),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildTimeField('Exit Time', _exitTime, () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: _exitTime,
                      );
                      if (picked != null && picked != _exitTime) {
                        setState(() => _exitTime = picked);
                      }
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.purple.withValues(alpha: 0.1),
                  border: Border.all(
                    color: Colors.purple.withValues(alpha: 0.3),
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info, color: Colors.purple),
                    SizedBox(width: 8),
                    Text(
                      'Valid Duration: 4 hours',
                      style: TextStyle(
                        color: Colors.purple,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving
                      ? null
                      : () async {
                          if (!_formKey.currentState!.validate()) return;
                          if (_residentId == null || _residentId!.isEmpty) {
                            return;
                          }
                          setState(() => _saving = true);
                          final messenger = ScaffoldMessenger.of(context);
                          final payload = <String, dynamic>{
                            'resident_id': _residentId,
                            if (_guardId != null && _guardId!.isNotEmpty)
                              'guard_id': _guardId,
                            'visitor_name': _visitorNameController.text.trim(),
                            'visitor_mobile': _mobileController.text.trim(),
                            'vehicle': _vehicleController.text.trim().isEmpty
                                ? null
                                : _vehicleController.text.trim(),
                            'purpose': _purpose,
                            'visit_date': _fmtDate(_visitDate),
                            'entry_time': _fmtTime(_entryTime),
                            'exit_time': _fmtTime(_exitTime),
                            'status': 'pending',
                          };
                          try {
                            final res = await context
                                .read<AdminAppState>()
                                .createPassRemote(payload);
                            if (res == null) {
                              messenger.showSnackBar(
                                const SnackBar(
                                  content: Text('Pass create failed'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              return;
                            }
                            if (!context.mounted) return;
                            Navigator.pop(context);
                            messenger.showSnackBar(
                              const SnackBar(
                                content: Text('Pass created successfully'),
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
                        },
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
                          'Create Gate Pass',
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
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF212121),
          ),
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

  Widget _buildDropdownField(
    String label,
    String value,
    List<String> items,
    Function(String?) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF212121),
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: value,
          decoration: const InputDecoration(border: OutlineInputBorder()),
          items: items
              .map(
                (item) =>
                    DropdownMenuItem<String>(value: item, child: Text(item)),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildDateField(String label, DateTime date, VoidCallback onTap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF212121),
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          child: InputDecorator(
            decoration: const InputDecoration(border: OutlineInputBorder()),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${date.day} ${_getMonthName(date.month)} ${date.year}',
                  style: const TextStyle(fontSize: 16),
                ),
                const Icon(Icons.calendar_today),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimeField(String label, TimeOfDay time, VoidCallback onTap) {
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';
    final formatted = '$hour:$minute $period';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF212121),
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          child: InputDecorator(
            decoration: const InputDecoration(border: OutlineInputBorder()),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(formatted, style: const TextStyle(fontSize: 16)),
                const Icon(Icons.schedule),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
