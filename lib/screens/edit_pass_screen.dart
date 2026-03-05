import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/admin_app_state.dart';
import '../models/admin_models.dart';

class EditPassScreen extends StatefulWidget {
  final GuardPass pass;

  const EditPassScreen({super.key, required this.pass});

  @override
  State<EditPassScreen> createState() => _EditPassScreenState();
}

class _EditPassScreenState extends State<EditPassScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _visitorNameController;
  late final TextEditingController _visitorMobileController;
  late final TextEditingController _vehicleController;

  late DateTime _visitDate;
  late TimeOfDay _entryTime;
  late TimeOfDay _exitTime;

  String _purpose = 'Guest';
  bool _isSaving = false;

  static const List<String> _purposes = [
    'Guest',
    'Delivery',
    'Service Provider',
    'Contractor',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _visitorNameController = TextEditingController(
      text: widget.pass.visitorName,
    );
    _visitorMobileController = TextEditingController(text: widget.pass.mobile);
    _vehicleController = TextEditingController(text: widget.pass.vehicle);
    _purpose = _purposes.contains(widget.pass.purpose)
        ? widget.pass.purpose
        : 'Guest';
    _visitDate = DateTime.tryParse(widget.pass.date) ?? DateTime.now();
    _entryTime =
        _tryParseTime(widget.pass.entryTime) ??
        const TimeOfDay(hour: 9, minute: 0);
    _exitTime =
        _tryParseTime(widget.pass.exitTime) ??
        const TimeOfDay(hour: 18, minute: 0);
  }

  @override
  void dispose() {
    _visitorNameController.dispose();
    _visitorMobileController.dispose();
    _vehicleController.dispose();
    super.dispose();
  }

  TimeOfDay? _tryParseTime(String value) {
    final parts = value.split(':');
    if (parts.length < 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _formatTime(TimeOfDay t) {
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  bool _isExitAfterEntry(TimeOfDay entry, TimeOfDay exit) {
    return (exit.hour * 60 + exit.minute) > (entry.hour * 60 + entry.minute);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _visitDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked == null) return;
    setState(() => _visitDate = picked);
  }

  Future<void> _pickEntryTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _entryTime,
    );
    if (picked == null) return;
    setState(() => _entryTime = picked);
  }

  Future<void> _pickExitTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _exitTime,
    );
    if (picked == null) return;
    setState(() => _exitTime = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_isExitAfterEntry(_entryTime, _exitTime)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Exit time must be after entry time'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await context.read<AdminAppState>().updatePassRemote(widget.pass.id, {
        'visitor_name': _visitorNameController.text.trim(),
        'visitor_mobile': _visitorMobileController.text.trim(),
        'vehicle': _vehicleController.text.trim(),
        'purpose': _purpose,
        'visit_date': _formatDate(_visitDate),
        'entry_time': _formatTime(_entryTime),
        'exit_time': _formatTime(_exitTime),
      });
      if (!context.mounted) return;
      navigator.pop();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Pass updated successfully'),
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
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pass = widget.pass;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Pass'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Flat: ${pass.flat} (${pass.residentName})',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _visitorNameController,
                decoration: const InputDecoration(
                  labelText: 'Visitor Name',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Visitor name is required'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _visitorMobileController,
                decoration: const InputDecoration(
                  labelText: 'Visitor Mobile',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Visitor mobile is required'
                    : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _purpose,
                decoration: const InputDecoration(
                  labelText: 'Purpose',
                  border: OutlineInputBorder(),
                ),
                items: _purposes
                    .map(
                      (p) => DropdownMenuItem<String>(value: p, child: Text(p)),
                    )
                    .toList(),
                onChanged: _isSaving
                    ? null
                    : (v) => setState(() => _purpose = v!),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _vehicleController,
                decoration: const InputDecoration(
                  labelText: 'Vehicle',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isSaving ? null : _pickDate,
                      icon: const Icon(Icons.calendar_today),
                      label: Text(_formatDate(_visitDate)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isSaving ? null : _pickEntryTime,
                      icon: const Icon(Icons.schedule),
                      label: Text('Entry: ${_formatTime(_entryTime)}'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isSaving ? null : _pickExitTime,
                      icon: const Icon(Icons.schedule),
                      label: Text('Exit: ${_formatTime(_exitTime)}'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Save Changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
