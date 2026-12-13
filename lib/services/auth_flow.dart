import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../Util/device_auth_store.dart';
import '../Util/firebase_api.dart';
import '../Util/user_data.dart';

Future<void> completeLogin(
  BuildContext context,
  Map<String, dynamic> response, {
  bool forcePinSetup = false,
}) async {
  final refreshToken = response['refresh_token']?.toString();
  if (response['success'] != true ||
      refreshToken == null ||
      refreshToken.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not establish a secure session.')),
    );
    return;
  }

  try {
    await DeviceAuthStore.saveRefreshToken(refreshToken);
  } on PlatformException {
    if (context.mounted) _showStorageError(context);
    return;
  } on MissingPluginException {
    if (context.mounted) _showStorageError(context);
    return;
  }
  if (!context.mounted) return;

  bool hasPin;
  try {
    if (forcePinSetup) {
      await DeviceAuthStore.clearPin();
    }
    hasPin = await DeviceAuthStore.hasPin();
  } on PlatformException {
    if (context.mounted) _showStorageError(context);
    return;
  } on MissingPluginException {
    if (context.mounted) _showStorageError(context);
    return;
  }
  if (!context.mounted) return;
  if (forcePinSetup || !hasPin) {
    context.go('/pin_setup', extra: response);
    return;
  }

  context.read<UserData>().loadFromLoginResponse(response);
  _registerDevice(response);
  context.go('/landing');
}

void _showStorageError(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Secure device storage is unavailable. Please try again.'),
    ),
  );
}

void loadAuthenticatedUser(
  BuildContext context,
  Map<String, dynamic> response,
) {
  context.read<UserData>().loadFromLoginResponse(response);
  _registerDevice(response);
}

void _registerDevice(Map<String, dynamic> response) {
  final userId = response['user_id']?.toString();
  if (userId != null && userId.isNotEmpty) {
    unawaited(FirebaseApi().registerDevice(userId));
  }
}
