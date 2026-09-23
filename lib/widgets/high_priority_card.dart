import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
class HighPriorityCard extends StatelessWidget {
  const HighPriorityCard(
    {super.key,
      required this.diagnostic,
  });
  final Map<String, dynamic> diagnostic;
  @override
  Widget build(BuildContext context) {
    print("High Priority Card");
    print(diagnostic);
    return SizedBox(
      width: double.infinity,
      
      child: Card(
      color: const Color.fromARGB(255, 75, 3, 3),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
            width: 150,
            height: 40,
            child: Card(
              color: const Color.fromARGB(255, 169, 16, 5),
              child: Padding(
                padding: const EdgeInsets.all(2.0),
                child: Row(
                  children:[
                    Icon(
                      Icons.priority_high,
                      color: Colors.red,
                      size: 28,
                    ),
                  
            Text(
              'High Priority',
              style: TextStyle(
                fontSize: Theme.of(context).textTheme.bodySmall?.fontSize,
                fontWeight: FontWeight.bold,
                color: const Color.fromARGB(255, 234, 140, 134),
              ),
            ),
          ],
        ),
      ),
            ) 
            ),
            Text(diagnostic['title'] ?? 'Unknown Issue',
              style: TextStyle(
                fontSize: Theme.of(context).textTheme.bodySmall?.fontSize,
                fontWeight: FontWeight.bold,
                color: const Color.fromARGB(255, 255, 255, 255),
              ),
            ),
            SizedBox(height: 8),
            Text(
              diagnostic['description'] ?? 'No description available',
              style: TextStyle(
                fontSize: Theme.of(context).textTheme.bodySmall?.fontSize,
                color: const Color.fromARGB(255, 255, 255, 255),
              ),
            ), 
            SizedBox(height: 8),
            SizedBox(height: 8),
            Text(
              "Severity Date - ${DateTime.parse(diagnostic['detected_at'] ?? 'Unknown date').toLocal().toString().split(' ')[0]}",
              style: TextStyle(
                fontSize: Theme.of(context).textTheme.bodySmall?.fontSize,
                color: const Color.fromARGB(255, 255, 255, 255),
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
    ),
    );
  }
}