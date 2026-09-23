import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MediumPriorityCard extends StatelessWidget {
  final Map<String, dynamic> diagnostic;

  const MediumPriorityCard({
    super.key,
    required this.diagnostic,
  });
  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color.fromARGB(255, 121, 82, 10), // Medium priority color (orange)
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              color: const Color.fromARGB(255, 178, 163, 26), // Medium priority label color (light orange)
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  'Medium Priority',
                  style: TextStyle(
                    fontSize: Theme.of(context).textTheme.bodySmall?.fontSize,
                    fontWeight: FontWeight.bold,
                    color: const Color.fromARGB(255, 255, 255, 255),
                  ),
                ),
              ),
            ),
            Text(
              diagnostic['title'] ?? 'Unknown Issue',
              style: TextStyle(
                fontSize: Theme.of(context).textTheme.bodySmall?.fontSize,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              diagnostic['description'] ?? 'No description available',
              style: TextStyle(
                fontSize: Theme.of(context).textTheme.bodySmall?.fontSize,
              ),
            ),
            SizedBox(height: 8),
            Text(
              "Severity Date - ${DateTime.parse(diagnostic['detected_at'] ?? 'Unknown date').toLocal().toString().split(' ')[0]}",
              style: TextStyle(
                fontSize: Theme.of(context).textTheme.bodySmall?.fontSize,
              ),
            ),
            TextButton(
              onPressed: () {
                // Add your button action here
                context.push('/diagnostic', extra: diagnostic); // Navigate to the diagnostic screen
              },
              child: const Text("Learn More"),
            ),
          ],
        ),
      ),
    );
  }
}