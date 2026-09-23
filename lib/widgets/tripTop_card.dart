import 'package:flutter/material.dart';

class TripTopCard extends StatelessWidget {
  final double miles;
  final int averageSpeed;
  final double fuelConsumed;
  final DateTime duration;


  const TripTopCard({
    super.key,
    required this.miles,
    required this.averageSpeed,
    required this.fuelConsumed,
    required this.duration,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
      ),
      elevation: 4.0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              
              
              children: [
                Text(
                  'Miles',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  '$miles mi',
                  style: TextStyle(fontSize: 14),
                ),
                Text("Average Speed",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  '$averageSpeed mph',
                  style: TextStyle(fontSize: 14),
                ),
              ]

            ),
            Column(
              children: [
                Text(
                  'Fuel Consumed',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  '$fuelConsumed gal',
                  style: TextStyle(fontSize: 14),
                ),
                SizedBox(height: 10),
                Text(
                  'Duration',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  '48m',
                  style: TextStyle(fontSize: 14),
                ),
                SizedBox(height: 10),
                Text("Vehicle Health",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  'Good',
                  style: TextStyle(fontSize: 14),
                ),
              ],
            ),
            Column(
            ),
          ],
        ),
      ),
    );
  }
}