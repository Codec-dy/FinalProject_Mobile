import 'package:flutter/material.dart';

class MaintenanceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final DateTime date;
  const MaintenanceCard({
    super.key,
    required this.icon,
    required this.title,
    required this.date,
  });


  @override
  Widget build(BuildContext context) {
  return Card(
    child: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 40),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Scheduled Date: ${date.toLocal()}'.split(' ')[0],
            style: const TextStyle(
              fontSize: 14,
            ),
          ),
        ],
      ),
    ),
  );
}
  }