import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../providers/admin_app_state.dart';
import '../models/admin_models.dart';
import 'admin_create_pass_screen.dart';
import 'pass_details_screen.dart';
import 'edit_pass_screen.dart';

class PassesManagementScreen extends StatefulWidget {
  const PassesManagementScreen({super.key});

  @override
  State<PassesManagementScreen> createState() => _PassesManagementScreenState();
}

class _PassesManagementScreenState extends State<PassesManagementScreen> {
  String _searchQuery = '';
  String _filterStatus = 'all';
  bool _isWorking = false;

  List<GuardPass> _filteredPasses(List<GuardPass> passes) {
    var filtered = passes
        .where(
          (pass) =>
              pass.visitorName.toLowerCase().contains(
                _searchQuery.toLowerCase(),
              ) ||
              pass.mobile.contains(_searchQuery) ||
              pass.id.toLowerCase().contains(_searchQuery.toLowerCase()),
        )
        .toList();
    if (_filterStatus != 'all') {
      filtered = filtered
          .where((pass) => pass.status == _filterStatus)
          .toList();
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AdminAppState>();
    final passes = _filteredPasses(appState.passes);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        title: const Text('Passes Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const AdminCreatePassScreen(),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search passes...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ),
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildFilterChip('All', 'all'),
                _buildFilterChip('Pending', 'pending'),
                _buildFilterChip('Checked In', 'checked-in'),
                _buildFilterChip('Checked Out', 'checked-out'),
              ],
            ),
          ),
          Expanded(
            child: passes.isEmpty
                ? Center(
                    child: Text(
                      'No passes found',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: passes.length,
                    itemBuilder: (context, index) =>
                        _buildPassCard(passes[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _filterStatus == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) => setState(() => _filterStatus = value),
        backgroundColor: Colors.grey.shade200,
        selectedColor: Colors.purple,
        labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
      ),
    );
  }

  Widget _buildPassCard(GuardPass pass) {
    Color getStatusColor() {
      switch (pass.status) {
        case 'pending':
          return Colors.orange;
        case 'checked-in':
          return Colors.blue;
        case 'checked-out':
          return Colors.green;
        default:
          return Colors.grey;
      }
    }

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
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    pass.visitorName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF212121),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: getStatusColor().withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    pass.status.toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: getStatusColor(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'ID: ${pass.id}',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Mobile: ${pass.mobile}',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Flat: ${pass.flat}',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Purpose: ${pass.purpose}',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Time: ${pass.entryTime} - ${pass.exitTime}',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                ),
                if (pass.actualEntry != null)
                  Expanded(
                    child: Text(
                      'Entry: ${pass.actualEntry}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PassDetailsScreen(passId: pass.id),
                    ),
                  ),
                  icon: const Icon(Icons.visibility),
                  label: const Text('View'),
                ),
                TextButton.icon(
                  onPressed: () => _showQRCode(pass),
                  icon: const Icon(Icons.qr_code),
                  label: const Text('QR'),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EditPassScreen(pass: pass),
                        ),
                      );
                    } else if (value == 'delete') {
                      _showDeletePassConfirmation(pass);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem<String>(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    PopupMenuItem<String>(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Delete', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
                if (pass.status == 'checked-in')
                  TextButton.icon(
                    onPressed: () => _showCheckOutDialog(pass),
                    icon: const Icon(Icons.logout, color: Colors.red),
                    label: const Text(
                      'Check Out',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
              ],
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

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Advanced Filters'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Date Range:'),
            const SizedBox(height: 8),
            const TextField(
              decoration: InputDecoration(
                hintText: 'From Date',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            const TextField(
              decoration: InputDecoration(
                hintText: 'To Date',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Purpose:'),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: 'all', child: Text('All')),
                DropdownMenuItem(value: 'guest', child: Text('Guest')),
                DropdownMenuItem(value: 'delivery', child: Text('Delivery')),
                DropdownMenuItem(value: 'service', child: Text('Service')),
              ],
              onChanged: (value) {},
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Filters applied'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  void _showQRCode(GuardPass pass) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('QR Code - ${pass.id}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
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
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(onPressed: () {}, child: const Text('Print')),
        ],
      ),
    );
  }

  void _showCheckOutDialog(GuardPass pass) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Check Out Visitor'),
        content: Text(
          'Are you sure you want to check out ${pass.visitorName}?',
        ),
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
                      await context.read<AdminAppState>().checkOutPassRemote(
                        pass.id,
                      );
                      if (!mounted || !dialogContext.mounted) return;
                      navigator.pop();
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text('Visitor checked out successfully'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } catch (e) {
                      if (!mounted || !dialogContext.mounted) return;
                      navigator.pop();
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text('Check-out failed: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    } finally {
                      if (mounted) setState(() => _isWorking = false);
                    }
                  },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Check Out'),
          ),
        ],
      ),
    );
  }
}
