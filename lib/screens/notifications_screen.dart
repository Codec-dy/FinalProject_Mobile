import 'package:flutter/material.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});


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
        title: const Text('Notifications'),
      ),
      body: Column(
      children: [
        const SizedBox(height: 20),
        const Text(
          'Notifications',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: ListView.builder(
            itemCount: 10, // Replace with your actual notification count
            itemBuilder: (context, index) {
              return ListTile(
                leading: const Icon(Icons.notifications),
                title: Text('Notification ${index + 1}'),
                subtitle: const Text('This is a sample notification.'),
                onTap: () {
                  // Handle notification tap
                },
              );
            },
          ),
        ),
      ],
    ),
    );
  }
}