import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'appbar.dart';

class BottomNavbar extends StatelessWidget {
  const BottomNavbar({
    required this.navigationShell,
    super.key,
  });

  final StatefulNavigationShell navigationShell;

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(),
      body: navigationShell, // Active tab body renders here static-free
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: navigationShell.currentIndex, // Syncs highlight automatically
        onTap: _onTap,
        type: BottomNavigationBarType.fixed, // Fixes display issues for 5 items
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.build),
            label: 'Diagnostics',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.directions_car),
            label: 'Vehicles',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.car_crash),
            label: 'Maintenance',
          ),
          
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'History',
          ),
        ],
      ),
    );
  }
}