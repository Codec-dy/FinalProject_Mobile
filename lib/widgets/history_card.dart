
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
class HistoryCard extends StatelessWidget {
  final DateTime date;
  final String time;
  final double mileage;
  final String healthStatus;

  const HistoryCard({
    super.key,
    required this.date,
    required this.time,
    required this.mileage,
    required this.healthStatus,
  });

  String _formatDate(DateTime date) {
    const monthNames = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final localDate = date.toLocal();
    return '${monthNames[localDate.month - 1]} ${localDate.day}, ${localDate.year}';
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        // Handle card tap if needed
        context.push("/trip"); 
      },
      child: Card(
        child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Trip - ${_formatDate(date)}',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
               Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                Text(
                  'Time',
                  style: TextStyle(fontSize: 14),
                ),
                SizedBox(height: 8),
                Text(time,
                  style: TextStyle(fontSize: 14),
                ),
               ]),
               SizedBox(width: 16),
               Column(children: [
                Text(
                  'Mileage',
                  style: TextStyle(fontSize: 14),
                ),
                SizedBox(height: 8),
                Text('${mileage.toStringAsFixed(1)} miles',
                  style: TextStyle(fontSize: 14),
                ),
               ]),
               SizedBox(width: 16),   
               Column(children: [
                Text(
                  'Health Status',
                  style: TextStyle(fontSize: 14),
                ),
                SizedBox(height: 8),
                Text(healthStatus,
                  style: TextStyle(fontSize: 14),
                ),
               ])   
                             ],
            ),
          ],
        ),
      ),
      ),
    );
  }
}
