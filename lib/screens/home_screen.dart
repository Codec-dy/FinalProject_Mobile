import 'package:flutter/material.dart';
import '../widgets/home_card.dart';


class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      body: Padding(
        padding: const EdgeInsets.only(top: 40.0),
        child: const HomeCard(),
      ),
    );
  }
}
