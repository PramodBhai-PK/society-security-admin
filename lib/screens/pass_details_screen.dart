import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../providers/admin_app_state.dart';
import '../models/admin_models.dart';
import 'edit_pass_screen.dart';

class PassDetailsScreen extends StatefulWidget {
  final String passId;

  const PassDetailsScreen({super.key, required this.passId});

  @override
  State<PassDetailsScreen> createState() => _PassDetailsScreenState();
}

class _PassDetailsScreenState extends State<PassDetailsScreen> {
  bool _isWorking = false;

  @override
  Widget build(BuildContext context) {
    final pass = context.select<AdminAppState, GuardPass?>(
      (state) => state.getPassById(widget.passId),
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        title: const Text('Pass Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: pass == null
            ? null
            : [
                if (pass.status == 'pending')
                  IconButton(
                    tooltip: 'Edit pass',
                    icon: const Icon(Icons.edit),
                    onPressed: _isWorking
                        ? null
                        : () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => EditPassScreen(pass: pass),
                            ),
                          ),
                  ),
                IconButton(
                  tooltip: 'Delete pass',
                  icon: const Icon(Icons.delete),
                  onPressed: _isWorking
                      ? null
                      : () => _showDeletePassConfirmation(pass),
                ),
              ],
      ),
      body: pass == null
          ? const Center(child: Text('Pass not found'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _getStatusBgColor(pass),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _getStatusColor(pass),
                        width: 2,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Current Status',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF757575),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _getStatusText(pass),
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: _getStatusColor(pass),
                              ),
                            ),
                          ],
                        ),
                        Icon(
                          _getStatusIcon(pass),
                          size: 32,
                          color: _getStatusColor(pass),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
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
                    child: Column(
                      children: [
                        const Text(
                          'QR Code',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF212121),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.purple, width: 2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: QrImageView(
                            data: pass.id,
                            version: QrVersions.auto,
                            size: 200.0,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Pass ID: ${pass.id}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            TextButton.icon(
                              onPressed: () {},
                              icon: const Icon(Icons.share),
                              label: const Text('Share'),
                            ),
                            TextButton.icon(
                              onPressed: () {},
                              icon: const Icon(Icons.print),
                              label: const Text('Print'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildDetailsSection('Visitor Information', Icons.person, [
                    _buildDetailRow('Name', pass.visitorName),
                    _buildDetailRow('Mobile', pass.mobile),
                    _buildDetailRow('Purpose', pass.purpose),
                    _buildDetailRow('Vehicle', pass.vehicle),
                  ]),
                  const SizedBox(height: 24),
                  _buildDetailsSection('Visit Details', Icons.home, [
                    _buildDetailRow(
                      'Flat',
                      '${pass.flat} (${pass.residentName})',
                    ),
                    _buildDetailRow('Date', pass.date),
                    _buildDetailRow(
                      'Expected Time',
                      '${pass.entryTime} - ${pass.exitTime}',
                    ),
                    if (pass.actualEntry != null)
                      _buildDetailRow(
                        'Actual Entry',
                        pass.actualEntry!,
                        Colors.green,
                      ),
                    if (pass.duration != null)
                      _buildDetailRow('Duration', pass.duration!),
                  ]),
                  const SizedBox(height: 24),
                  if (pass.status == 'pending')
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isWorking
                            ? null
                            : () async {
                                setState(() => _isWorking = true);
                                final messenger = ScaffoldMessenger.of(context);
                                try {
                                  await context
                                      .read<AdminAppState>()
                                      .checkInPassRemote(pass.id);
                                  if (!context.mounted) return;
                                  messenger.showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Visitor checked in successfully',
                                      ),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                } catch (e) {
                                  if (!context.mounted) return;
                                  messenger.showSnackBar(
                                    SnackBar(
                                      content: Text('Check-in failed: $e'),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                } finally {
                                  if (mounted) {
                                    setState(() => _isWorking = false);
                                  }
                                }
                              },
                        icon: const Icon(Icons.login),
                        label: const Text('Check In Visitor'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  if (pass.status == 'checked-in')
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isWorking
                            ? null
                            : () async {
                                setState(() => _isWorking = true);
                                final messenger = ScaffoldMessenger.of(context);
                                try {
                                  await context
                                      .read<AdminAppState>()
                                      .checkOutPassRemote(pass.id);
                                  if (!context.mounted) return;
                                  messenger.showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Visitor checked out successfully',
                                      ),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                } catch (e) {
                                  if (!context.mounted) return;
                                  messenger.showSnackBar(
                                    SnackBar(
                                      content: Text('Check-out failed: $e'),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                } finally {
                                  if (mounted) {
                                    setState(() => _isWorking = false);
                                  }
                                }
                              },
                        icon: const Icon(Icons.logout),
                        label: const Text('Check Out Visitor'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  void _showDeletePassConfirmation(GuardPass pass) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Pass'),
        content: Text('Delete pass ${pass.id} for ${pass.visitorName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: _isWorking
                ? null
                : () async {
                    final messenger = ScaffoldMessenger.of(context);
                    final navigator = Navigator.of(dialogContext);
                    setState(() => _isWorking = true);
                    try {
                      await context.read<AdminAppState>().deletePassRemote(
                        pass.id,
                      );
                      if (!mounted || !dialogContext.mounted) return;
                      navigator.pop();
                      Navigator.of(context).pop();
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text('Pass deleted successfully'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } catch (e) {
                      if (!mounted || !dialogContext.mounted) return;
                      navigator.pop();
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text('Delete failed: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    } finally {
                      if (mounted) setState(() => _isWorking = false);
                    }
                  },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(GuardPass pass) {
    switch (pass.status) {
      case 'pending':
        return Colors.orange;
      case 'checked-in':
        return Colors.blue;
      case 'checked-out':
        return Colors.green;
      case 'expired':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Color _getStatusBgColor(GuardPass pass) {
    switch (pass.status) {
      case 'pending':
        return Colors.orange.shade100;
      case 'checked-in':
        return Colors.blue.shade100;
      case 'checked-out':
        return Colors.green.shade100;
      case 'expired':
        return Colors.red.shade100;
      default:
        return Colors.grey.shade100;
    }
  }

  IconData _getStatusIcon(GuardPass pass) {
    switch (pass.status) {
      case 'checked-in':
      case 'checked-out':
        return Icons.check_circle;
      case 'expired':
        return Icons.cancel;
      default:
        return Icons.schedule;
    }
  }

  String _getStatusText(GuardPass pass) {
    switch (pass.status) {
      case 'pending':
        return 'Pending';
      case 'checked-in':
        return 'Checked In';
      case 'checked-out':
        return 'Checked Out';
      case 'expired':
        return 'Expired';
      default:
        return pass.status;
    }
  }

  Widget _buildDetailsSection(
    String title,
    IconData icon,
    List<Widget> children,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, [Color? valueColor]) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, color: Color(0xFF757575)),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: valueColor ?? const Color(0xFF212121),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
