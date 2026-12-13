import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../Util/api_service.dart';
import '../Util/user_data.dart';

class MaintenanceScreen extends StatefulWidget {
  const MaintenanceScreen({super.key});

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  List<Map<String, dynamic>> _records = [];
  bool _isLoading = true;
  bool _isSaving = false;
  String? _error;
  String? _selectedId;

  String? get _vehicleId {
    final id = context.read<UserData>().vehicleInfo?['id']?.toString();
    return id == null || id.isEmpty ? null : id;
  }

  List<Map<String, dynamic>> get _scheduled =>
      _records.where((record) => record['completed'] != true).toList();

  List<Map<String, dynamic>> get _completed =>
      _records.where((record) => record['completed'] == true).toList();

  List<Map<String, dynamic>> get _overdue {
    final today = DateTime.now();
    return _scheduled.where((record) {
      final date = DateTime.tryParse(
        record['scheduled_date']?.toString() ?? '',
      );
      return date != null &&
          DateTime(
            date.year,
            date.month,
            date.day,
          ).isBefore(DateTime(today.year, today.month, today.day));
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadRecords());
  }

  Future<void> _loadRecords() async {
    final vehicleId = _vehicleId;
    if (vehicleId == null) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'Sign in and add a vehicle to manage its maintenance.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });
    final response = await ApiService.fetchData(
      dest: 'maintenance?vehicle_id=${Uri.encodeQueryComponent(vehicleId)}',
    );
    if (!mounted) return;
    if (response == null || response['success'] != true) {
      setState(() {
        _isLoading = false;
        _error = 'Could not load maintenance. Check your connection and retry.';
      });
      return;
    }

    final items = response['maintenance'];
    setState(() {
      _records = items is List
          ? items.whereType<Map<String, dynamic>>().toList()
          : [];
      _selectedId = null;
      _isLoading = false;
    });
  }

  Future<void> _showScheduleDialog() async {
    final result = await showDialog<_MaintenanceDraft>(
      context: context,
      builder: (context) => const _ScheduleMaintenanceDialog(),
    );
    if (result == null || !mounted) return;

    final vehicleId = _vehicleId;
    if (vehicleId == null) return;
    setState(() => _isSaving = true);
    final response = await ApiService.sendData(
      dest: 'maintenance',
      bodyJson: {
        'vehicle_id': vehicleId,
        'title': result.title,
        'notes': result.notes,
        'scheduled_date': DateFormat('yyyy-MM-dd').format(result.date),
      },
    );
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (response?['success'] == true) {
      await _loadRecords();
      _showMessage('Maintenance scheduled.');
    } else {
      _showMessage(
        response?['detail']?.toString() ??
            'Could not schedule maintenance. Please try again.',
      );
    }
  }

  Future<void> _completeSelected() async {
    final id = _selectedId;
    final vehicleId = _vehicleId;
    if (id == null || vehicleId == null || _isSaving) return;
    setState(() => _isSaving = true);
    final response = await ApiService.updateData(
      dest:
          'maintenance/${Uri.encodeComponent(id)}/complete?vehicle_id=${Uri.encodeQueryComponent(vehicleId)}',
      bodyJson: const {},
    );
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (response?['success'] == true) {
      await _loadRecords();
      _showMessage('Maintenance marked as complete.');
    } else {
      _showMessage(
        response?['detail']?.toString() ??
            'Could not complete maintenance. Please try again.',
      );
    }
  }

  Future<void> _deleteSchedule(Map<String, dynamic> record) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete schedule?'),
        content: Text('Delete "${record['title']}" from your schedule?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete != true || !mounted) return;

    final vehicleId = _vehicleId;
    final id = record['id']?.toString();
    if (vehicleId == null || id == null) return;
    setState(() => _isSaving = true);
    final response = await ApiService.deleteData(
      dest:
          'maintenance/${Uri.encodeComponent(id)}?vehicle_id=${Uri.encodeQueryComponent(vehicleId)}',
    );
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (response?['success'] == true) {
      await _loadRecords();
      _showMessage('Schedule deleted.');
    } else {
      _showMessage(
        response?['detail']?.toString() ??
            'Could not delete the schedule. Please try again.',
      );
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildStat({
    required String label,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF0A2034),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$count',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    label,
                    style: const TextStyle(color: Colors.white60, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, int count) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text('$count', style: const TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordCard(
    Map<String, dynamic> record, {
    required bool completed,
  }) {
    final id = record['id']?.toString();
    final selected = !completed && id != null && id == _selectedId;
    final scheduledDate = DateTime.tryParse(
      record['scheduled_date']?.toString() ?? '',
    );
    final completedAt = DateTime.tryParse(
      record['completed_at']?.toString() ?? '',
    );
    final notes = record['notes']?.toString().trim() ?? '';

    return Card(
      color: const Color(0xFF0A2034),
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? Colors.lightBlueAccent : Colors.white12,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: completed
            ? null
            : () => setState(() => _selectedId = selected ? null : id),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                completed
                    ? Icons.check_circle_rounded
                    : selected
                    ? Icons.radio_button_checked
                    : Icons.build_circle_outlined,
                color: completed ? Colors.greenAccent : Colors.lightBlueAccent,
                size: 25,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record['title']?.toString() ?? 'Maintenance',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${completed ? 'Scheduled' : 'Due'} ${scheduledDate == null ? 'date unavailable' : DateFormat.yMMMd().format(scheduledDate)}',
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 13,
                      ),
                    ),
                    if (completedAt != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        'Completed ${DateFormat.yMMMd().format(completedAt)}',
                        style: const TextStyle(
                          color: Colors.greenAccent,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    if (notes.isNotEmpty) ...[
                      const SizedBox(height: 7),
                      Text(
                        notes,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (!completed)
                IconButton(
                  tooltip: 'Delete schedule',
                  onPressed: _isSaving ? null : () => _deleteSchedule(record),
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.redAccent,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final overdueIds = _overdue.map((record) => record['id']).toSet();
    final upcoming =
        _scheduled
            .where((record) => !overdueIds.contains(record['id']))
            .toList()
          ..sort(
            (a, b) => (a['scheduled_date'] as String).compareTo(
              b['scheduled_date'] as String,
            ),
          );
    final overdue = [..._overdue]
      ..sort(
        (a, b) => (a['scheduled_date'] as String).compareTo(
          b['scheduled_date'] as String,
        ),
      );
    final completed = [..._completed]
      ..sort(
        (a, b) => (b['scheduled_date'] as String).compareTo(
          a['scheduled_date'] as String,
        ),
      );

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _loadRecords,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Maintenance',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildStat(
                  label: 'Upcoming',
                  count: upcoming.length,
                  icon: Icons.event_available_rounded,
                  color: Colors.lightBlueAccent,
                ),
                const SizedBox(width: 10),
                _buildStat(
                  label: 'Overdue',
                  count: overdue.length,
                  icon: Icons.warning_amber_rounded,
                  color: Colors.orangeAccent,
                ),
                const SizedBox(width: 10),
                _buildStat(
                  label: 'Completed',
                  count: completed.length,
                  icon: Icons.check_circle_outline_rounded,
                  color: Colors.greenAccent,
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _isSaving ? null : _showScheduleDialog,
                    icon: const Icon(Icons.add),
                    label: const Text('Schedule maintenance'),
                  ),
                ),
              ],
            ),
            if (_selectedId != null) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonalIcon(
                  onPressed: _isSaving ? null : _completeSelected,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check_circle_outline),
                  label: Text(
                    _isSaving ? 'Updating...' : 'Mark selected as complete',
                  ),
                ),
              ),
            ],
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(36),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 28),
                child: Column(
                  children: [
                    const Icon(
                      Icons.cloud_off_outlined,
                      size: 36,
                      color: Colors.white54,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 10),
                    TextButton.icon(
                      onPressed: _loadRecords,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              )
            else ...[
              _buildSectionTitle('Overdue', overdue.length),
              if (overdue.isEmpty)
                _buildEmptyState('No overdue maintenance.')
              else
                ...overdue.map(
                  (record) => _buildRecordCard(record, completed: false),
                ),
              _buildSectionTitle('Upcoming', upcoming.length),
              if (upcoming.isEmpty)
                _buildEmptyState('No upcoming maintenance scheduled.')
              else
                ...upcoming.map(
                  (record) => _buildRecordCard(record, completed: false),
                ),
              _buildSectionTitle('Completed maintenance', completed.length),
              if (completed.isEmpty)
                _buildEmptyState('Completed maintenance will appear here.')
              else
                ...completed.map(
                  (record) => _buildRecordCard(record, completed: true),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(text, style: const TextStyle(color: Colors.white54)),
    );
  }
}

class _MaintenanceDraft {
  const _MaintenanceDraft({
    required this.title,
    required this.notes,
    required this.date,
  });

  final String title;
  final String notes;
  final DateTime date;
}

class _ScheduleMaintenanceDialog extends StatefulWidget {
  const _ScheduleMaintenanceDialog();

  @override
  State<_ScheduleMaintenanceDialog> createState() =>
      _ScheduleMaintenanceDialogState();
}

class _ScheduleMaintenanceDialogState
    extends State<_ScheduleMaintenanceDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _date;

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final today = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _date ?? today,
      firstDate: DateTime(today.year - 10),
      lastDate: DateTime(today.year + 20, 12, 31),
    );
    if (date != null) setState(() => _date = date);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Schedule maintenance'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                autofocus: true,
                maxLength: 120,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Maintenance item',
                  hintText: 'e.g. Oil change',
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a maintenance item'
                    : null,
              ),
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                maxLength: 500,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.calendar_month_outlined),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _date == null
                          ? 'Choose a scheduled date'
                          : 'Scheduled ${DateFormat.yMMMd().format(_date!)}',
                    ),
                  ),
                  OutlinedButton(
                    onPressed: _selectDate,
                    child: Text(_date == null ? 'Choose date' : 'Change'),
                  ),
                ],
              ),
              if (_date == null)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Select a date before scheduling.',
                      style: TextStyle(color: Colors.orangeAccent),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            if (_date == null) {
              setState(() {});
              return;
            }
            Navigator.pop(
              context,
              _MaintenanceDraft(
                title: _titleController.text.trim(),
                notes: _notesController.text.trim(),
                date: _date!,
              ),
            );
          },
          child: const Text('Schedule'),
        ),
      ],
    );
  }
}
