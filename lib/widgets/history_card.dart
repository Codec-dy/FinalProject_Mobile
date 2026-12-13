import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class HistoryCard extends StatelessWidget {
  final Map data;

  const HistoryCard({super.key, required this.data});

  DateTime? _dateTime(String key) {
    final dynamic value = data[key];
    if (value == null) {
      return null;
    }
    return DateTime.tryParse(value.toString())?.toLocal();
  }

  String _duration() {
    final DateTime? startTime = _dateTime('start_time');
    final DateTime? endTime = _dateTime('end_time');
    if (startTime == null || endTime == null || endTime.isBefore(startTime)) {
      return 'Duration unavailable';
    }

    final Duration duration = endTime.difference(startTime);
    if (duration.inHours > 0) {
      final int minutes = duration.inMinutes.remainder(60);
      return '${duration.inHours}h ${minutes}m';
    }
    if (duration.inMinutes > 0) {
      return '${duration.inMinutes} min';
    }
    return '${duration.inSeconds} sec';
  }

  @override
  Widget build(BuildContext context) {
    final DateTime? startTime = _dateTime('start_time');
    final String dateText = startTime == null
        ? 'Date unavailable'
        : DateFormat('MMM d, yyyy').format(startTime);
    final String timeText = startTime == null
        ? '--:--'
        : DateFormat('h:mm a').format(startTime);

    return Container(
      margin: const EdgeInsets.only(bottom: 13.0),
      decoration: BoxDecoration(
        color: const Color(0xFF0A2034),
        borderRadius: BorderRadius.circular(18.0),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18.0),
        child: InkWell(
          borderRadius: BorderRadius.circular(18.0),
          onTap: () {
            context.push('/trip', extra: data);
          },
          child: Padding(
            padding: const EdgeInsets.all(17.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42.0,
                      height: 42.0,
                      decoration: BoxDecoration(
                        color: Colors.lightBlueAccent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(13.0),
                      ),
                      child: const Icon(
                        Icons.route_rounded,
                        color: Colors.lightBlueAccent,
                        size: 22.0,
                      ),
                    ),
                    const SizedBox(width: 12.0),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            dateText,
                            style: const TextStyle(
                              fontSize: 15.0,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4.0),
                          Text(
                            'Started at $timeText',
                            style: const TextStyle(
                              fontSize: 12.0,
                              color: Colors.white60,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white54,
                    ),
                  ],
                ),
                const SizedBox(height: 16.0),
                Divider(
                  height: 1.0,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
                const SizedBox(height: 14.0),
                Row(
                  children: [
                    Expanded(
                      child: _buildTripDetail(
                        icon: Icons.timer_outlined,
                        label: 'Duration',
                        value: _duration(),
                      ),
                    ),
                    const SizedBox(width: 10.0),
                    Expanded(
                      child: _buildTripDetail(
                        icon: Icons.check_circle_outline_rounded,
                        label: 'Status',
                        value: 'Completed',
                        valueColor: Colors.greenAccent,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTripDetail({
    required IconData icon,
    required String label,
    required String value,
    Color valueColor = Colors.white,
  }) {
    return Row(
      children: [
        Icon(icon, size: 17.0, color: Colors.white54),
        const SizedBox(width: 8.0),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 11.0, color: Colors.white54),
              ),
              const SizedBox(height: 3.0),
              Text(
                value,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.0,
                  color: valueColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
