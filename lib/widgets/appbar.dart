import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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
      default:
        return 'DriveSense AI';
    }
  }

  void _openMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.show_chart),
                title: const Text('Live Data'),
                onTap: () {
                  Navigator.pop(context);
                  context.push('/live-data');
                },
              ),
              ListTile(
                leading: const Icon(Icons.map),
                title: const Text('Maps'),
                onTap: () {
                  Navigator.pop(context);
                  context.push('/maps');
                },
              ),
              ListTile(
                leading: const Icon(Icons.directions_car),
                title: const Text('My Car'),
                onTap: () {
                  Navigator.pop(context);
                  context.push('/my-car');
                },
              ),
              
              ListTile(
                leading: const Icon(Icons.person),
                title: const Text('Profile'),
                onTap: () {
                  Navigator.pop(context);
                  context.push('/profile');
                },
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Logout'),
                onTap: () {
                  context.go('/');
                },
              ),
            ],
          ),
        );
      },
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
          icon: const Icon(Icons.question_mark),
          onPressed: () {
            // Add your search action here
          },
        ),
        IconButton(
          icon: const Icon(Icons.notification_add),
          onPressed: () {
            // Add your search action here
            context.push('/notifications'); // Navigate to the notifications screen
          },
        ),
      ],
      title: Text(_getTitle(context)),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
} 