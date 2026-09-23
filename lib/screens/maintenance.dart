import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import '../widgets/maintenace_card.dart';
class MaintenanceScreen extends StatelessWidget {
  const MaintenanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      body: SingleChildScrollView(
        child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 16),
          Text(
            "Upcoming Maintenance",
            style: TextStyle(
              fontSize: Theme.of(context).textTheme.bodyLarge?.fontSize,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
          MaintenanceCard(
            icon: Icons.build,
            title: 'Oil Change',
            date: DateTime.now(),
          ),
          SizedBox(width: 1),
          MaintenanceCard(
            icon: Icons.bolt,
            title: 'Battery Check',
            date: DateTime.now().add(Duration(days: 7)),
          ),
          SizedBox(width: 1),
          MaintenanceCard(
            icon: Icons.tire_repair,
            title: 'Tire Rotation',
            date: DateTime.now().add(Duration(days: 14)),
          ),
          
          ],
        ),
        
      ),
      SizedBox(height: 16),
      Text(
        "Maintenance History",
        style: TextStyle(
          fontSize: Theme.of(context).textTheme.bodyLarge?.fontSize,
          fontWeight: FontWeight.bold,
        ),
      ),
      SizedBox(height: 16),
      TextButton(onPressed: () {}, child: Text("+ Add Maintenance")),
        ],
        ),
      ),
    );
  }
}
