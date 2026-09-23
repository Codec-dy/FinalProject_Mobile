import 'package:flutter/material.dart';
import '../widgets/history_card.dart';

class HistoryScreen extends StatelessWidget {
  final List<Map<String, dynamic>> historyData;

  // 1. Move non-const default data to a static final list
  static final List<Map<String, dynamic>> _defaultHistoryData = [
    {
      'date': DateTime(2023, 1, 15),
      'time': '10:30 AM',
      'mileage': 15000.0,
      'healthStatus': 'Good',
    },
    {
      'date': DateTime(2023, 2, 20),
      'time': '2:45 PM',
      'mileage': 20000.0,
      'healthStatus': 'Fair',
    },
    {
      'date': DateTime(2023, 3, 5),
      'time': '9:15 AM',
      'mileage': 25000.0,
      'healthStatus': 'Excellent',
    },
  ];

  // 2. Initialize historyData safely in the constructor
  HistoryScreen({
    super.key,
    List<Map<String, dynamic>>? historyData,
  }) : historyData = historyData ?? _defaultHistoryData;

  @override
  Widget build(BuildContext context) {
    // 3. Return body content directly (Scaffold is handled by ScaffoldWithNavBar)
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: historyData.map((data) {
          return HistoryCard(
            date: data['date'],
            time: data['time'],
            mileage: data['mileage'],
            healthStatus: data['healthStatus'],
          );
        }).toList(),
      ),
    );
  }
}