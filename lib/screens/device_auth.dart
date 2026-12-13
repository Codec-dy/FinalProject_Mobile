import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../Util/api_service.dart';
import '../Util/device_auth_store.dart';
import '../Util/firebase_api.dart';
import '../Util/user_data.dart';
import '../services/auth_flow.dart';

class AuthStartupScreen extends StatefulWidget {
  const AuthStartupScreen({super.key});

  @override
  State<AuthStartupScreen> createState() => _AuthStartupScreenState();
}

class _AuthStartupScreenState extends State<AuthStartupScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _restoreSession());
  }

  Future<void> _restoreSession() async {
    try {
      final refreshToken = await DeviceAuthStore.readRefreshToken();
      if (!mounted) return;

      if (refreshToken == null || refreshToken.isEmpty) {
        context.go('/');
        return;
      }

      if (await DeviceAuthStore.hasPin()) {
        if (mounted) context.go('/pin_unlock');
        return;
      }

      final response = await ApiService.sendData(
        dest: 'session/refresh',
        bodyJson: {'refresh_token': refreshToken},
      );
      if (!mounted) return;

      if (response?['success'] == true &&
          response?['refresh_token'] is String) {
        await DeviceAuthStore.saveRefreshToken(
          response!['refresh_token'] as String,
        );
        if (mounted) context.go('/pin_setup', extra: response);
      } else {
        await DeviceAuthStore.clearSession();
        if (mounted) context.go('/login');
      }
    } on MissingPluginException {
      if (mounted) context.go('/');
    } on PlatformException {
      if (mounted) context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}

class DevicePinSetupScreen extends StatefulWidget {
  final Map<String, dynamic> response;

  const DevicePinSetupScreen({super.key, required this.response});

  @override
  State<DevicePinSetupScreen> createState() => _DevicePinSetupScreenState();
}

class _DevicePinSetupScreenState extends State<DevicePinSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pinController = TextEditingController();
  final _confirmPinController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _pinController.dispose();
    _confirmPinController.dispose();
    super.dispose();
  }

  Future<void> _savePin() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;

    final refreshToken = widget.response['refresh_token']?.toString();
    if (refreshToken == null || refreshToken.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your session could not be saved.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      await DeviceAuthStore.savePinAndSession(
        pin: _pinController.text,
        refreshToken: refreshToken,
      );
    } on PlatformException {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Secure storage is unavailable.')),
      );
      return;
    } on MissingPluginException {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Secure storage is unavailable.')),
      );
      return;
    }
    if (!mounted) return;

    loadAuthenticatedUser(context, widget.response);
    context.go('/landing');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create app PIN')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Create a 4-digit PIN to unlock this app on this device.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  _pinField(_pinController, 'Create PIN'),
                  const SizedBox(height: 16),
                  _pinField(_confirmPinController, 'Confirm PIN'),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _isSaving ? null : _savePin,
                    child: Text(_isSaving ? 'Saving...' : 'Save PIN'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _pinField(TextEditingController controller, String label) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      obscureText: true,
      maxLength: 4,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        counterText: '',
      ),
      validator: (value) {
        if (value == null || !RegExp(r'^\d{4}$').hasMatch(value)) {
          return 'Enter exactly 4 digits';
        }
        if (identical(controller, _confirmPinController) &&
            value != _pinController.text) {
          return 'PINs do not match';
        }
        return null;
      },
    );
  }
}

class DevicePinUnlockScreen extends StatefulWidget {
  const DevicePinUnlockScreen({super.key});

  @override
  State<DevicePinUnlockScreen> createState() => _DevicePinUnlockScreenState();
}

class _DevicePinUnlockScreenState extends State<DevicePinUnlockScreen> {
  final _pinController = TextEditingController();
  bool _isUnlocking = false;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _unlock() async {
    if (_isUnlocking || !RegExp(r'^\d{4}$').hasMatch(_pinController.text)) {
      return;
    }

    final lockRemaining = await DeviceAuthStore.pinLockRemaining();
    if (!mounted) return;
    if (lockRemaining != null) {
      _showMessage(
        'Too many attempts. Try again in ${lockRemaining.inSeconds + 1} seconds.',
      );
      return;
    }

    setState(() => _isUnlocking = true);
    final isCorrect = await DeviceAuthStore.verifyPin(_pinController.text);
    if (!mounted) return;
    if (!isCorrect) {
      setState(() => _isUnlocking = false);
      final lockRemaining = await DeviceAuthStore.pinLockRemaining();
      if (mounted) {
        _showMessage(
          lockRemaining == null
              ? 'Incorrect PIN.'
              : 'Too many attempts. Try again in ${lockRemaining.inSeconds + 1} seconds.',
        );
      }
      return;
    }

    final refreshToken = await DeviceAuthStore.readRefreshToken();
    if (!mounted) return;
    if (refreshToken == null || refreshToken.isEmpty) {
      setState(() => _isUnlocking = false);
      context.go('/login');
      return;
    }

    final response = await ApiService.sendData(
      dest: 'session/refresh',
      bodyJson: {'refresh_token': refreshToken},
    );
    if (!mounted) return;

    final newRefreshToken = response?['refresh_token']?.toString();
    if (response?['success'] != true ||
        newRefreshToken == null ||
        newRefreshToken.isEmpty) {
      setState(() => _isUnlocking = false);
      _showMessage(
        'Could not restore your session. Sign in with your password.',
      );
      return;
    }

    await DeviceAuthStore.saveRefreshToken(newRefreshToken);
    if (!mounted) return;
    context.read<UserData>().loadFromLoginResponse(response!);
    final userId = response['user_id']?.toString();
    if (userId != null && userId.isNotEmpty) {
      unawaited(FirebaseApi().registerDevice(userId));
    }
    context.go('/landing');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Unlock DriveSense')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Enter your 4-digit app PIN',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _pinController,
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  maxLength: 4,
                  decoration: const InputDecoration(
                    labelText: 'PIN',
                    border: OutlineInputBorder(),
                    counterText: '',
                  ),
                  onSubmitted: (_) => _unlock(),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _isUnlocking ? null : _unlock,
                  child: Text(_isUnlocking ? 'Unlocking...' : 'Unlock'),
                ),
                TextButton(
                  onPressed: _isUnlocking
                      ? null
                      : () => context.go('/login?resetPin=true'),
                  child: const Text('Forgot PIN? Sign in to reset it'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
