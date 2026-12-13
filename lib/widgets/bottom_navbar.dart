import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'appbar.dart';

class BottomNavbar extends StatelessWidget {
  const BottomNavbar({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final bool isSelected = navigationShell.currentIndex == index;

    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: label,
        child: InkWell(
          onTap: () => _onTap(index),
          borderRadius: BorderRadius.circular(16.0),
          child: SizedBox(
            height: 58.0,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 22.0,
                  color: isSelected ? Colors.lightBlueAccent : Colors.white60,
                ),
                const SizedBox(height: 4.0),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.0,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: isSelected ? Colors.white : Colors.white60,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCenterItem() {
    final bool isSelected = navigationShell.currentIndex == 2;

    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: 'Vehicles',
        child: InkWell(
          onTap: () => _onTap(2),
          customBorder: const CircleBorder(),
          child: SizedBox(
            height: 58.0,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Positioned(
                  top: -8.0,
                  child: Container(
                    width: 54.0,
                    height: 54.0,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isSelected
                            ? const [Color(0xFF4FC3F7), Color(0xFF1976D2)]
                            : const [Color(0xFF274B68), Color(0xFF16324A)],
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.16),
                        width: 1.0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withValues(
                            alpha: isSelected ? 0.34 : 0.16,
                          ),
                          blurRadius: 14.0,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.directions_car_filled_rounded,
                      size: 28.0,
                      color: isSelected ? Colors.white : Colors.lightBlue[100],
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  child: Text(
                    'Vehicles',
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 10.0,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: isSelected ? Colors.white : Colors.white60,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(),
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF071726),
          border: Border(
            top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              blurRadius: 16.0,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8.0, 7.0, 8.0, 5.0),
            child: Row(
              children: [
                _buildNavItem(
                  index: 0,
                  icon: Icons.home_rounded,
                  label: 'Home',
                ),
                _buildNavItem(
                  index: 1,
                  icon: Icons.build_rounded,
                  label: 'Diagnostics',
                ),
                _buildCenterItem(),
                _buildNavItem(
                  index: 3,
                  icon: Icons.car_crash_rounded,
                  label: 'Maintenance',
                ),
                _buildNavItem(
                  index: 4,
                  icon: Icons.history_rounded,
                  label: 'History',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
