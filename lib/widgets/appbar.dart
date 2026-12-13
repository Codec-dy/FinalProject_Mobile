import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../Util/api_service.dart';
import '../Util/device_auth_store.dart';
import '../Util/user_data.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({super.key});

  String _getTitle(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    switch (location) {
      case '/landing':
        return 'Home';
      case '/diagnostics':
        return 'Diagnostics';
      case '/maintenance':
        return 'Vehicles';
      case '/history':
        return 'History';
      case '/profile':
        return 'Profile';
      case '/chatbox':
        return 'Vehicle Assistant';
      case '/my-car':
        return 'My Car';
      default:
        return 'DriveSense AI';
    }
  }

  void _openMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Container(
            padding: const EdgeInsets.fromLTRB(20.0, 12.0, 20.0, 16.0),
            decoration: const BoxDecoration(
              color: Color(0xFF0A2034),
              borderRadius: BorderRadius.vertical(top: Radius.circular(26.0)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38.0,
                  height: 4.0,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(4.0),
                  ),
                ),
                const SizedBox(height: 20.0),
                Row(
                  children: [
                    Container(
                      width: 46.0,
                      height: 46.0,
                      decoration: BoxDecoration(
                        color: Colors.lightBlueAccent.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(15.0),
                      ),
                      child: const Icon(
                        Icons.directions_car_filled_rounded,
                        color: Colors.lightBlueAccent,
                        size: 24.0,
                      ),
                    ),
                    const SizedBox(width: 13.0),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DriveSense AI',
                          style: TextStyle(
                            fontSize: 17.0,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 3.0),
                        Text(
                          'Your vehicle at a glance',
                          style: TextStyle(
                            fontSize: 12.0,
                            color: Colors.white60,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 18.0),
                Divider(color: Colors.white.withValues(alpha: 0.08)),
                const SizedBox(height: 8.0),
                _buildMenuItem(
                  icon: Icons.smart_toy_outlined,
                  title: 'Vehicle Assistant',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.push('/chatbox');
                  },
                ),
                // _buildMenuItem(
                //   icon: Icons.map_outlined,
                //   title: 'Maps',
                //   onTap: () {
                //     Navigator.pop(sheetContext);
                //     context.push('/maps');
                //   },
                // ),
                _buildMenuItem(
                  icon: Icons.directions_car_filled_outlined,
                  title: 'My Car',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.push('/my-car');
                  },
                ),
                _buildMenuItem(
                  icon: Icons.person_outline_rounded,
                  title: 'Profile',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.push('/profile');
                  },
                ),
                const SizedBox(height: 8.0),
                Divider(color: Colors.white.withValues(alpha: 0.08)),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.0),
                  ),
                  leading: const Icon(
                    Icons.logout_rounded,
                    color: Color(0xFFFF8585),
                  ),
                  title: const Text(
                    'Logout',
                    style: TextStyle(
                      color: Color(0xFFFF8585),
                      fontSize: 14.0,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    final refreshToken =
                        await DeviceAuthStore.readRefreshToken();
                    if (refreshToken != null) {
                      await ApiService.sendData(
                        dest: 'session/logout',
                        bodyJson: {'refresh_token': refreshToken},
                      );
                    }
                    await DeviceAuthStore.clearAll();
                    if (context.mounted) {
                      context.read<UserData>().clear();
                      context.go('/');
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 10.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.0)),
      leading: Icon(icon, color: Colors.lightBlueAccent),
      title: Text(
        title,
        style: const TextStyle(fontSize: 14.0, fontWeight: FontWeight.w500),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios_rounded,
        size: 14.0,
        color: Colors.white38,
      ),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.menu),
        onPressed: () {
          _openMenu(context);
        },
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.notification_add),
          onPressed: () {
            // Add your search action here
            context.push(
              '/notifications',
            ); // Navigate to the notifications screen
          },
        ),
      ],
      title: Text(_getTitle(context)),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
