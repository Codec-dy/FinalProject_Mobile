import 'package:flutter/material.dart';

class PredictiveCard extends StatelessWidget {
 
  final String title;
  final String description;
  final double percentage;
  final String attention;
  final String judgement;
  final IconData icon;
  

  const PredictiveCard({
    super.key,
    this.title = "Predictive Information",
    this.description = "Additional predictive details can be displayed here.",
    this.percentage = 100.0,
    this.attention = "None",
    this.judgement = "Pending",
    this.icon = Icons.info,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
            children: [
              Icon(icon, size: 24),
              SizedBox(width: 8),
              Text(
              title,
              style: TextStyle(fontSize: Theme.of(context).textTheme.bodyLarge?.fontSize, fontWeight: FontWeight.bold),
            )
            ]),
            SizedBox(height: 8),
            Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 100,
                    height: 100,
                  child: CircularProgressIndicator(
                    value: percentage / 100,
                    strokeWidth: 8,
                    backgroundColor: Colors.grey.shade800,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                    strokeCap: StrokeCap.round,
                  )),
                  Text(
                    "${percentage.round()}%",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),

            SizedBox(height: 8),
            Text(
              description,
              style: TextStyle(fontSize: Theme.of(context).textTheme.bodySmall?.fontSize),
            ),
            SizedBox(height: 8),
            Text(
              "Judgement: $judgement",
              style: TextStyle(fontSize: Theme.of(context).textTheme.bodySmall?.fontSize),
            ),
            SizedBox(height: 8),
            Divider(),
            SizedBox(height: 8),
            Text(
              "Attention: $attention",
              style: TextStyle(fontSize: Theme.of(context).textTheme.bodySmall?.fontSize),
            ),

          ],
        ),
      ),
    );
  }
}