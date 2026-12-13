import 'package:flutter/material.dart';

class TripTopCard extends StatelessWidget {
  final double miles;
  final int averageSpeed;
  final String duration;

  const TripTopCard({
    super.key,
    required this.miles,
    required this.averageSpeed,
    required this.duration,
  });

  Widget _buildMetric({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13.0, horizontal: 8.0),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.045),
          borderRadius: BorderRadius.circular(14.0),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.lightBlueAccent, size: 20.0),
            const SizedBox(height: 9.0),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15.0,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4.0),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11.0, color: Colors.white60),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: const Color(0xFF0A2034),
        borderRadius: BorderRadius.circular(20.0),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Trip summary',
            style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 13.0),
          Row(
            children: [
              _buildMetric(
                icon: Icons.route_rounded,
                label: 'Distance',
                value: '${miles.toStringAsFixed(1)} mi',
              ),
              const SizedBox(width: 9.0),
              _buildMetric(
                icon: Icons.speed_rounded,
                label: 'Avg. speed',
                value: '$averageSpeed mph',
              ),
              const SizedBox(width: 9.0),
              _buildMetric(
                icon: Icons.timer_outlined,
                label: 'Duration',
                value: duration,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
