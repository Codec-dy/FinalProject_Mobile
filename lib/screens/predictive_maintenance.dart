import 'package:flutter/material.dart';
import '../widgets/predictive_card.dart';

class PredictiveMaintenanceScreen extends StatelessWidget {
  const PredictiveMaintenanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Text(
              'System Health Overview',
              style: TextStyle(fontSize: Theme.of(context).textTheme.bodyLarge?.fontSize, fontWeight: FontWeight.bold),
            ),

            SizedBox(height: 16),

            PredictiveCard(
              title: "Engine Health",
              description: "The engine is operating within normal parameters.",
              percentage: 85.0,
              attention: "Monitor oil levels",
              judgement: "Good",
              icon: Icons.engineering,
            ),
            SizedBox(height: 16),
            PredictiveCard(
              title: "Transmission Health",
              description: "The transmission is functioning properly.",
              percentage: 90.0,
              attention: "Check fluid levels periodically",
              judgement: "Good",
              icon: Icons.settings,
            ),
            SizedBox(height: 16),
            PredictiveCard(
              title: "Brake System Health",
              description: "The brake system is functioning correctly.",
              percentage: 95.0,
              attention: "Inspect brake pads regularly",
              judgement: "Good",
              icon: Icons.tire_repair,
            ),
            SizedBox(height: 16),
            PredictiveCard(
              title: "Battery Health",
              description: "The battery is in good condition.",
              percentage: 92.0,
              attention: "Check battery terminals periodically",
              judgement: "Good",
              icon: Icons.battery_full,
            ),
            SizedBox(height: 16),
            PredictiveCard(
              title: "Tire Health",
              description: "The tires are in good condition.",
              percentage: 88.0,
              attention: "Check tire pressure regularly",
              judgement: "Good",
              icon: Icons.tire_repair,
            ),
            SizedBox(height: 16),
            PredictiveCard(
              title: "Coolant System Health",
              description: "The coolant system is functioning properly.",
              percentage: 89.0,
              attention: "Check coolant levels regularly",
              judgement: "Good",
              icon: Icons.water,
            ),
          ],
        ),
      ),
    );
  }
}