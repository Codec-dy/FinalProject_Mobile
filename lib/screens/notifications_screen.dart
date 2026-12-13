import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../Util/api_service.dart';
import '../Util/user_data.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String? _vehicleId;
  String? _error;
  List<Map<String, dynamic>> _notifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final vehicleId = context.read<UserData>().vehicleInfo?['id']?.toString();
      if (vehicleId == null || vehicleId.isEmpty) {
        setState(() {
          _isLoading = false;
          _error = 'Sign in and add a vehicle to view notifications.';
        });
        return;
      }
      _vehicleId = vehicleId;
      _loadNotifications();
    });
  }

  Future<void> _loadNotifications() async {
    final vehicleId = _vehicleId;
    if (vehicleId == null) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    final response = await ApiService.fetchData(
      dest: 'notifications?vehicle_id=${Uri.encodeQueryComponent(vehicleId)}',
    );
    if (!mounted) return;

    if (response == null || response['success'] != true) {
      setState(() {
        _isLoading = false;
        _error = 'Could not load notifications. Please try again.';
      });
      return;
    }

    final rawNotifications = response['notifications'];
    setState(() {
      _isLoading = false;
      _notifications = rawNotifications is List
          ? rawNotifications.whereType<Map<String, dynamic>>().toList()
          : [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: RefreshIndicator(
        onRefresh: _loadNotifications,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
          children: [
            const Text(
              'Your updates',
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 5),
            const Text(
              'Vehicle alerts and important activity, all in one place.',
              style: TextStyle(fontSize: 13, color: Colors.white60),
            ),
            const SizedBox(height: 18),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 45),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              _buildMessage(
                icon: Icons.cloud_off_rounded,
                title: 'Notifications unavailable',
                message: _error!,
                action: TextButton(
                  onPressed: _loadNotifications,
                  child: const Text('Try again'),
                ),
              )
            else if (_notifications.isEmpty)
              _buildMessage(
                icon: Icons.notifications_none_rounded,
                title: 'You’re all caught up',
                message:
                    'New diagnostic, maintenance, and vehicle-health alerts will appear here.',
              )
            else
              ..._notifications.map(_buildNotificationCard),
          ],
        ),
      ),
    );
  }

  Widget _buildMessage({
    required IconData icon,
    required String title,
    required String message,
    Widget? action,
  }) {
    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
      decoration: BoxDecoration(
        color: const Color(0xFF0A2034),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 38, color: Colors.lightBlueAccent),
          const SizedBox(height: 13),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              height: 1.45,
              color: Colors.white60,
            ),
          ),
          if (action != null) ...[const SizedBox(height: 8), action],
        ],
      ),
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> notification) {
    final eventType = notification['event_type']?.toString() ?? '';
    final (icon, color) = switch (eventType) {
      'diagnostic' => (Icons.error_outline_rounded, const Color(0xFFFF8A80)),
      'maintenance' => (Icons.build_circle_outlined, Colors.lightBlueAccent),
      'predictive_fault' => (
        Icons.warning_amber_rounded,
        const Color(0xFFFFC66D),
      ),
      _ => (Icons.notifications_active_outlined, Colors.white70),
    };
    final detectedAt = DateTime.tryParse(
      notification['detected_at']?.toString() ?? '',
    );
    final dateText = detectedAt == null
        ? 'Date unavailable'
        : DateFormat.yMMMd().add_jm().format(detectedAt.toLocal());

    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF0A2034),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: color, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notification['header']?.toString() ?? 'Vehicle notification',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  notification['notes']?.toString() ?? '',
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 9),
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 13,
                      color: Colors.white38,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      dateText,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.white54,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
