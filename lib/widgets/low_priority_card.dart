import 'package:flutter/material.dart';

class LowPriorityCard extends StatelessWidget { 
  final Map<String, dynamic> diagnostic;
  const LowPriorityCard({
    super.key,
    required this.diagnostic,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color.fromARGB(255, 48, 54, 48), // Low priority color (green)
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              color: const Color.fromARGB(255, 62, 83, 62), // Low priority label color (light green)
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  'Low Priority',
                  style: TextStyle(
                    fontSize: Theme.of(context).textTheme.bodySmall?.fontSize,
                    fontWeight: FontWeight.bold,
                    color: const Color.fromARGB(255, 255, 255, 255),
                  ),
                ),
              ),
            ),    
            const SizedBox(height: 8.0),
            Text(
              diagnostic['title'] ?? 'Unknown Issue',
              style: TextStyle(
                fontSize: Theme.of(context).textTheme.bodyMedium?.fontSize,
                fontWeight: FontWeight.bold,
                color: const Color.fromARGB(255, 255, 255, 255),
              ),
            ),
            const SizedBox(height: 8.0),
            Text(
              diagnostic['description'] ?? 'No description available',
              style: TextStyle(
                fontSize: Theme.of(context).textTheme.bodyMedium?.fontSize,
                color: const Color.fromARGB(255, 255, 255, 255),
              ),
            ),
            const SizedBox(height: 8.0),
            Text(
              DateTime.parse(diagnostic['detected_at'] ?? 'Unknown date').toLocal().toString().split(' ')[0],
              style: TextStyle(
                fontSize: Theme.of(context).textTheme.bodySmall?.fontSize,
                color: const Color.fromARGB(255, 255, 255, 255),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
