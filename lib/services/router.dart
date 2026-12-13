import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/tripDetails_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/login_screen.dart';
import '../screens/signup_screen.dart';
import '../screens/landing_screen.dart';
import '../screens/diagnostics_screen.dart';
import '../screens/predictive_maintenance.dart';
import '../screens/predictive_system_details.dart';
import '../widgets/bottom_navbar.dart';
import '../widgets/predictive_card.dart';
import '../screens/diagnostic_screen.dart';
import '../screens/maintenance.dart';
import '../screens/history_screen.dart';
import '../screens/home_screen.dart';
import '../screens/device_auth.dart';
import '../screens/profile.dart';
import '../screens/mycar_screen.dart';
import '../screens/chatbox.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

//Get user details from the backend API after login

/// Global session holder so user details are available across all pages
/// after login, without needing to re-fetch on every screen.
class UserSession {
  UserSession._();

  /// Holds the currently logged-in user's details.
  /// Listen to this via [ValueListenableBuilder] to react to changes.
  static final ValueNotifier<Map<String, dynamic>?> currentUser =
      ValueNotifier<Map<String, dynamic>?>(null);

  static bool get isLoggedIn => currentUser.value != null;

  /// Fetch the logged-in user's details from the backend using the
  /// auth token and store them globally in [currentUser].
  static Future<Map<String, dynamic>?> fetchUserDetails({
    required String baseUrl,
    required String token,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/user/me'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        currentUser.value = data;
        return data;
      }
    } catch (_) {
      // Silently fail; caller can check UserSession.currentUser.value
    }
    return null;
  }

  /// Clear the stored user details (e.g. on logout).
  static void clear() {
    currentUser.value = null;
  }
}

final GoRouter router = GoRouter(
  initialLocation: '/startup',
  routes: [
    GoRoute(
      path: '/startup',
      builder: (context, state) => const AuthStartupScreen(),
    ),
    // Standalone screens (No Bottom Navbar)
    GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: '/pin_setup',
      builder: (context, state) =>
          DevicePinSetupScreen(response: state.extra as Map<String, dynamic>),
    ),
    GoRoute(
      path: '/pin_unlock',
      builder: (context, state) => const DevicePinUnlockScreen(),
    ),
    GoRoute(
      path: '/signup',
      builder: (context, state) => const PersonalInfoScreen(),
    ),

    GoRoute(
      path: '/email_verification',
      builder: (context, state) {
        final e = state.extra as Map<String, dynamic>;
        return SignupScreen(data: e);
      },
    ),

    GoRoute(
      path: '/vehicle_info',
      builder: (context, state) {
        final e = state.extra as Map<String, dynamic>;
        return VehicleInfoScreen(data: e);
      },
    ),

    GoRoute(
      path: '/diagnostic',
      builder: (context, state) {
        final e = state.extra as Map<String, dynamic>;
        return DiagnosticScreen(data: e);
      },
    ),

    GoRoute(
      path: '/trip',
      builder: (context, state) {
        final Map<dynamic, dynamic> telemetryData =
            state.extra as Map<dynamic, dynamic>;
        return TripDetailsScreen(telemetryData: telemetryData);
      },
    ),
    GoRoute(
      path: '/notifications',
      builder: (context, state) => const NotificationsScreen(),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(path: '/my-car', builder: (context, state) => const MyCarScreen()),
    GoRoute(
      path: '/chatbox',
      builder: (context, state) => const ChatboxScreen(),
    ),
    // Shell Route for Tab Navigation (Persistent Navbar)
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return BottomNavbar(navigationShell: navigationShell);
      },
      branches: [
        // Tab 0: Landing / Home
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/landing',
              builder: (context, state) => const LandingScreen(),
            ),
          ],
        ),

        // Tab 1: Diagnostics
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/diagnostics',
              builder: (context, state) => const DiagnosticsScreen(),
            ),
          ],
        ),

        // Tab 2: Predictive Maintenance
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/predictive_maintenance',
              builder: (context, state) => const PredictiveMaintenanceScreen(),
              routes: [
                GoRoute(
                  path: 'details',
                  builder: (context, state) => PredictiveSystemDetailsScreen(
                    system: state.extra as PredictiveSystem,
                  ),
                ),
              ],
            ),
          ],
        ),
        // Tab 3: Maintenance / Vehicles
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/maintenance',
              builder: (context, state) => const MaintenanceScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/history',
              builder: (context, state) => HistoryScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);
