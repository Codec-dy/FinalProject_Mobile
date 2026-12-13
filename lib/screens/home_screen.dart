import 'package:flutter/material.dart';
import '../widgets/home_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF071A2A), Color(0xFF03101B), Color(0xFF061523)],
          ),
        ),
        child: const SafeArea(
          child: HomeCard(),
        ),
      ),
    );
  }
}
