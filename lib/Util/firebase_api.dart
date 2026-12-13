import 'dart:async';
import 'dart:developer' as developer;

import 'package:firebase_messaging/firebase_messaging.dart';
import 'api_service.dart';

class FirebaseApi {
  static String? _registeredUserId;
  static String? _registeredToken;
  static bool _registrationListenerAttached = false;

  final _firebaseMessaging = FirebaseMessaging.instance;

  Future<void> handleBackgroundMessage(RemoteMessage message) async {
    developer.log(
      'Received background notification: ${message.messageId}',
      name: 'DriveSense.notifications',
    );
  }

  Future<void> initNotifications() async {
    await _firebaseMessaging.requestPermission();
    if (!_registrationListenerAttached) {
      _firebaseMessaging.onRegistered.listen((token) {
        _registeredToken = token;
        final userId = _registeredUserId;
        if (userId != null) {
          unawaited(_registerToken(userId, token));
        }
      });
      _registrationListenerAttached = true;
    }
    await _firebaseMessaging.register();
    FirebaseMessaging.onBackgroundMessage(handleBackgroundMessage);
  }

  Future<void> registerDevice(String userId) async {
    _registeredUserId = userId;
    final token = _registeredToken;
    if (token != null && token.isNotEmpty) {
      await _registerToken(userId, token);
    }
  }

  Future<void> _registerToken(String userId, String token) async {
    try {
      final response = await ApiService.sendData(
        dest: 'notifications/device-token',
        bodyJson: {'user_id': userId, 'fcm_token': token},
      );
      if (response?['success'] != true) {
        developer.log(
          'Could not register this device for notifications.',
          name: 'DriveSense.notifications',
        );
      }
    } catch (error) {
      developer.log(
        'Could not register this device for notifications.',
        name: 'DriveSense.notifications',
        error: error,
      );
    }
  }
}
