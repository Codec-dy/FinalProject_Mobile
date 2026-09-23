import 'package:flutter/material.dart';
import '../widgets/tripTop_card.dart';

class TripDetailsScreen extends StatelessWidget {
  const TripDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text('Trip Details'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TripTopCard(
            miles: 120.5,
            averageSpeed: 60,
            fuelConsumed: 10.5,
            duration: DateTime.now(),
          ),
          SizedBox(height: 26),
          Text("Trip Route Map"),
          
        ]

      )
    );
  }
}