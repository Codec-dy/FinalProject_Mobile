import 'dart:math';

import "package:flutter/material.dart";
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../Util/api_service.dart';
import '../Util/email.dart';
import '../services/auth_flow.dart';

class PhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final String input = newValue.text;
    final bool isInternational = input.trimLeft().startsWith('+');
    String digits = input.replaceAll(RegExp(r'\D'), '');

    if (isInternational) {
      digits = digits.substring(0, digits.length.clamp(0, 15).toInt());
    } else {
      digits = digits.substring(0, digits.length.clamp(0, 10).toInt());
    }

    final String formatted;
    if (isInternational) {
      final List<String> groups = [];
      for (int end = digits.length; end > 0; end -= 3) {
        final int start = (end - 3).clamp(0, end).toInt();
        groups.insert(0, digits.substring(start, end));
      }
      formatted = '+${groups.join(' ')}';
    } else if (digits.length <= 3) {
      formatted = digits.isEmpty ? '' : '($digits';
    } else if (digits.length <= 6) {
      formatted = '(${digits.substring(0, 3)}) ${digits.substring(3)}';
    } else {
      formatted =
          '(${digits.substring(0, 3)}) ${digits.substring(3, 6)}-${digits.substring(6)}';
    }

    final int digitCountBeforeCursor = input
        .substring(
          0,
          newValue.selection.extentOffset.clamp(0, input.length).toInt(),
        )
        .replaceAll(RegExp(r'\D'), '')
        .length
        .clamp(0, digits.length)
        .toInt();
    int cursorOffset = isInternational ? 1 : 0;
    int digitsPassed = 0;
    while (cursorOffset < formatted.length &&
        digitsPassed < digitCountBeforeCursor) {
      if (RegExp(r'\d').hasMatch(formatted[cursorOffset])) {
        digitsPassed++;
      }
      cursorOffset++;
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursorOffset),
    );
  }
}

class SignUpCard extends StatefulWidget {
  final Map<String, dynamic> data;
  // final Function(String make, String model) onVehicleSelected;
  SignUpCard({super.key, required this.data}) {
    print(data);
  }

  @override
  State<SignUpCard> createState() => _SignUpCardState();
}

class _SignUpCardState extends State<SignUpCard> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController makeController = TextEditingController();
  final TextEditingController modelController = TextEditingController();
  final TextEditingController yearController = TextEditingController();
  final TextEditingController mileageController = TextEditingController();
  String? _selectedMake;
  String? _selectedModel;
  String? _selectedFuelType;
  bool _isLoading = false;

  static const Map<String, List<String>> vehicleData = {
    'Ford': ['C-Max', 'F-150', 'Fusion', 'Mustang', 'Explorer', 'Escape'],
    'Toyota': ['Camry', 'Corolla', 'RAV4', 'Tacoma', 'Highlander'],
    'Honda': ['Civic', 'Accord', 'CR-V', 'Pilot'],
    'Chevrolet': ['Silverado', 'Malibu', 'Equinox', 'Tahoe'],
  };

  @override
  void dispose() {
    makeController.dispose();
    modelController.dispose();
    yearController.dispose();
    mileageController.dispose();
    super.dispose();
  }

  String? _validateYear(String? value) {
    final int? year = int.tryParse(value?.trim() ?? '');
    final int currentYear = DateTime.now().year;
    if (year == null || year < 1886 || year > currentYear + 1) {
      return 'Enter a valid model year';
    }

    return null;
  }

  String? _validateMileage(String? value) {
    final int? mileage = int.tryParse(value?.trim() ?? '');
    if (mileage == null || mileage < 0) {
      return 'Enter a valid mileage';
    }

    return null;
  }

  Future<void> _submitForm() async {
    if (_isLoading || !_formKey.currentState!.validate()) {
      return;
    }

    final Map<String, dynamic> payload = {
      "make": _selectedMake,
      "model": _selectedModel,
      "year": yearController.text.trim(),
      "mileage": mileageController.text.trim(),
      "engine": "2.5l",
      "fuel_type": _selectedFuelType,
    };
    payload.addAll(widget.data["data"]);
    final random = Random.secure();
    payload["vin"] =
        '${random.nextInt(9) + 1}${List.generate(16, (_) => random.nextInt(10)).join()}';

    setState(() {
      _isLoading = true;
    });

    final response = await ApiService.sendData(
      dest: 'signup',
      bodyJson: payload,
    );

    if (!mounted) {
      return;
    }

    if (response != null) {
      final loginResponse = await ApiService.sendData(
        dest: 'login',
        bodyJson: {
          'email': payload['email'],
          'password': payload['password_hash'],
        },
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _isLoading = false;
      });

      if (loginResponse?['success'] == true) {
        await completeLogin(context, loginResponse!);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Your account was created, but automatic login failed. Please log in.',
            ),
          ),
        );
        context.go('/login');
      }
    } else {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Signup failed. Please check your details and try again.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<String> makes = vehicleData.keys.toList();
    final List<String> availableModels = _selectedMake != null
        ? vehicleData[_selectedMake]!
        : [];
    final ThemeData theme = Theme.of(context);

    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(4.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480.0),
            child: Card(
              color: const Color.fromARGB(255, 8, 32, 53),
              elevation: 8.0,
              shadowColor: Colors.black.withValues(alpha: 0.28),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24.0),
                side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(26.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 58.0,
                          height: 58.0,
                          decoration: BoxDecoration(
                            color: Colors.blue.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(18.0),
                          ),
                          child: const Icon(
                            Icons.directions_car_outlined,
                            color: Colors.blueAccent,
                            size: 30.0,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18.0),
                      Text(
                        "Add Your Vehicle",
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineLarge?.copyWith(
                          fontSize: 22.0,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8.0),
                      Text(
                        "Tell us a little about your car",
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 26.0),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedMake,
                        style: const TextStyle(fontSize: 15.0),
                        decoration: _vehicleInputDecoration(
                          label: 'Make',
                          icon: Icons.directions_car_filled_outlined,
                        ),
                        hint: const Text('Select Make'),
                        items: makes.map((make) {
                          return DropdownMenuItem<String>(
                            value: make,
                            child: Text(make),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          setState(() {
                            _selectedMake = newValue;
                            _selectedModel = null;
                          });
                        },
                        validator: (value) =>
                            value == null ? 'Please select a make' : null,
                      ),
                      const SizedBox(height: 16.0),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _selectedModel,
                              isExpanded: true,
                              style: const TextStyle(fontSize: 15.0),
                              decoration: _vehicleInputDecoration(
                                label: 'Model',
                                icon: Icons.car_repair_outlined,
                              ),
                              hint: Text(
                                _selectedMake == null
                                    ? 'Select make first'
                                    : 'Select Model',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              items: availableModels.map((model) {
                                return DropdownMenuItem<String>(
                                  value: model,
                                  child: Text(
                                    model,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              }).toList(),
                              onChanged: _selectedMake == null
                                  ? null
                                  : (newValue) {
                                      setState(() {
                                        _selectedModel = newValue;
                                      });
                                    },
                              validator: (value) => value == null
                                  ? 'Please select a model'
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 12.0),
                          Expanded(
                            child: TextFormField(
                              controller: yearController,
                              style: const TextStyle(fontSize: 15.0),
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              validator: _validateYear,
                              decoration: _vehicleInputDecoration(
                                label: 'Year',
                                icon: Icons.calendar_today_outlined,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16.0),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: mileageController,
                              style: const TextStyle(fontSize: 15.0),
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              validator: _validateMileage,
                              decoration: _vehicleInputDecoration(
                                label: 'Mileage',
                                icon: Icons.speed_outlined,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12.0),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _selectedFuelType,
                              isExpanded: true,
                              style: const TextStyle(fontSize: 15.0),
                              decoration: _vehicleInputDecoration(
                                label: 'Fuel Type',
                                icon: Icons.local_gas_station_outlined,
                              ),
                              hint: const Text('Select fuel type'),
                              items: const [
                                DropdownMenuItem(
                                  value: 'gas',
                                  child: Text('Gas'),
                                ),
                                DropdownMenuItem(
                                  value: 'diesel',
                                  child: Text('Diesel'),
                                ),
                              ],
                              onChanged: (newValue) {
                                setState(() {
                                  _selectedFuelType = newValue;
                                });
                              },
                              validator: (value) => value == null
                                  ? 'Please select a fuel type'
                                  : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24.0),
                      SizedBox(
                        height: 52.0,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _submitForm,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14.0),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 22.0,
                                  height: 22.0,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.0,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  "Continue",
                                  style: TextStyle(
                                    fontSize: 15.0,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _vehicleInputDecoration({
    required String label,
    required IconData icon,
    String? hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon),
      labelStyle: const TextStyle(fontSize: 14.0),
      hintStyle: const TextStyle(fontSize: 12.0, color: Colors.white54),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.04),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14.0)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.0),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.16)),
      ),
    );
  }
}

class PersonalInfo extends StatefulWidget {
  const PersonalInfo({super.key});

  @override
  State<PersonalInfo> createState() => _PersonalInfoState();
}

class _PersonalInfoState extends State<PersonalInfo> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  bool get _hasMinimumLength => passwordController.text.length >= 8;
  bool get _hasUppercase => RegExp(r'[A-Z]').hasMatch(passwordController.text);
  bool get _hasLowercase => RegExp(r'[a-z]').hasMatch(passwordController.text);
  bool get _hasNumber => RegExp(r'[0-9]').hasMatch(passwordController.text);
  bool get _hasSpecialCharacter =>
      RegExp(r'[^A-Za-z0-9\s]').hasMatch(passwordController.text);

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    phoneController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  String? _validateName(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your $fieldName';
    }

    return null;
  }

  String? _validateEmail(String? value) {
    final String email = value?.trim() ?? '';
    if (email.isEmpty) {
      return 'Please enter your email';
    }

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Please enter a valid email';
    }

    return null;
  }

  String? _validatePhone(String? value) {
    final String phone = value?.trim() ?? '';
    if (phone.isEmpty) {
      return 'Please enter your phone number';
    }

    final String digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 7 || digits.length > 15) {
      return 'Enter a valid phone number';
    }

    if (!RegExp(r'^[+0-9().\-\s]+$').hasMatch(phone)) {
      return 'Use only numbers and phone symbols';
    }

    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter a password';
    }

    if (!_hasMinimumLength ||
        !_hasUppercase ||
        !_hasLowercase ||
        !_hasNumber ||
        !_hasSpecialCharacter) {
      return 'Please meet all password requirements';
    }

    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }

    if (value != passwordController.text) {
      return 'Passwords do not match';
    }

    return null;
  }

  void _submitForm(BuildContext context) {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final firstName = firstNameController.text.trim();
    final lastName = lastNameController.text.trim();
    final email = emailController.text;
    final password = passwordController.text;

    final e = {
      "first_name": firstName,
      "last_name": lastName,
      "phone": phoneController.text.trim(),
      "email": email.trim(),
      "password_hash": password,
    };
    context.push("/email_verification", extra: e);
  }

  Widget _buildPasswordRequirement(String text, bool isMet) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7.0),
      child: Row(
        children: [
          Icon(
            isMet ? Icons.check_circle : Icons.circle_outlined,
            size: 16.0,
            color: isMet ? Colors.greenAccent : Colors.white54,
          ),
          const SizedBox(width: 8.0),
          Text(
            text,
            style: TextStyle(
              color: isMet ? Colors.greenAccent : Colors.white70,
              fontSize: 13.0,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(4.0),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480.0),
          child: Card(
            color: const Color.fromARGB(255, 8, 32, 53),
            elevation: 8.0,
            shadowColor: Colors.black.withValues(alpha: 0.28),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24.0),
              side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(26.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 58.0,
                        height: 58.0,
                        decoration: BoxDecoration(
                          color: Colors.blue.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(18.0),
                        ),
                        child: const Icon(
                          Icons.person_add_alt_1_rounded,
                          color: Colors.blueAccent,
                          size: 30.0,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18.0),
                    Text(
                      "Create Account",
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineLarge?.copyWith(
                        fontSize: 22.0,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      "Enter your details to get started",
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 26.0),
                    TextFormField(
                      controller: firstNameController,
                      style: const TextStyle(fontSize: 15.0),
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      validator: (value) => _validateName(value, 'first name'),
                      decoration: _signupInputDecoration(
                        label: 'First Name',
                        icon: Icons.person_outline,
                      ),
                    ),
                    const SizedBox(height: 16.0),
                    TextFormField(
                      controller: lastNameController,
                      style: const TextStyle(fontSize: 15.0),
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      validator: (value) => _validateName(value, 'last name'),
                      decoration: _signupInputDecoration(
                        label: 'Last Name',
                        icon: Icons.person_outline,
                      ),
                    ),
                    const SizedBox(height: 16.0),
                    TextFormField(
                      controller: emailController,
                      style: const TextStyle(fontSize: 15.0),
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      validator: _validateEmail,
                      decoration: _signupInputDecoration(
                        label: 'Email',
                        icon: Icons.email_outlined,
                        hint: 'you@example.com',
                      ),
                    ),
                    const SizedBox(height: 16.0),
                    TextFormField(
                      controller: phoneController,
                      style: const TextStyle(fontSize: 15.0),
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.telephoneNumber],
                      inputFormatters: [PhoneNumberFormatter()],
                      validator: _validatePhone,
                      decoration: _signupInputDecoration(
                        label: 'Phone',
                        icon: Icons.phone_outlined,
                        hint: '(555) 123-4567',
                      ),
                    ),
                    const SizedBox(height: 16.0),
                    TextFormField(
                      controller: passwordController,
                      style: const TextStyle(fontSize: 15.0),
                      obscureText: !_isPasswordVisible,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.newPassword],
                      validator: _validatePassword,
                      onChanged: (_) {
                        setState(() {});
                      },
                      decoration: _signupInputDecoration(
                        label: 'Password',
                        icon: Icons.key_outlined,
                        suffixIcon: IconButton(
                          tooltip: _isPasswordVisible
                              ? 'Hide password'
                              : 'Show password',
                          onPressed: () {
                            setState(() {
                              _isPasswordVisible = !_isPasswordVisible;
                            });
                          },
                          icon: Icon(
                            _isPasswordVisible
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12.0),
                    Container(
                      padding: const EdgeInsets.all(14.0),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(14.0),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Password must include:',
                            style: TextStyle(
                              fontSize: 14.0,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 10.0),
                          _buildPasswordRequirement(
                            'At least 8 characters',
                            _hasMinimumLength,
                          ),
                          _buildPasswordRequirement(
                            'One uppercase letter',
                            _hasUppercase,
                          ),
                          _buildPasswordRequirement(
                            'One lowercase letter',
                            _hasLowercase,
                          ),
                          _buildPasswordRequirement('One number', _hasNumber),
                          _buildPasswordRequirement(
                            'One special character',
                            _hasSpecialCharacter,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16.0),
                    TextFormField(
                      controller: confirmPasswordController,
                      style: const TextStyle(fontSize: 15.0),
                      obscureText: !_isConfirmPasswordVisible,
                      textInputAction: TextInputAction.done,
                      validator: _validateConfirmPassword,
                      onFieldSubmitted: (_) => _submitForm(context),
                      decoration: _signupInputDecoration(
                        label: 'Confirm Password',
                        icon: Icons.lock_outline,
                        suffixIcon: IconButton(
                          tooltip: _isConfirmPasswordVisible
                              ? 'Hide password'
                              : 'Show password',
                          onPressed: () {
                            setState(() {
                              _isConfirmPasswordVisible =
                                  !_isConfirmPasswordVisible;
                            });
                          },
                          icon: Icon(
                            _isConfirmPasswordVisible
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24.0),
                    SizedBox(
                      height: 52.0,
                      child: ElevatedButton(
                        onPressed: () => _submitForm(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14.0),
                          ),
                        ),
                        child: const Text(
                          "Create Account",
                          style: TextStyle(
                            fontSize: 15.0,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _signupInputDecoration({
    required String label,
    required IconData icon,
    String? hint,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon),
      suffixIcon: suffixIcon,
      labelStyle: const TextStyle(
        fontSize: 14.0,
        fontWeight: FontWeight.normal,
      ),
      floatingLabelStyle: const TextStyle(
        fontSize: 14.0,
        fontWeight: FontWeight.w500,
        color: Colors.blueAccent,
      ),
      hintStyle: const TextStyle(
        fontSize: 14.0,
        fontWeight: FontWeight.normal,
        color: Colors.white54,
      ),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.04),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14.0)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.0),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.16)),
      ),
    );
  }
}

class EmailVerification extends StatefulWidget {
  final String otp;
  final Map<String, dynamic> data;
  const EmailVerification({super.key, required this.otp, required this.data});

  @override
  State<EmailVerification> createState() => _EmailVerificationState();
}

class _EmailVerificationState extends State<EmailVerification> {
  final TextEditingController verificationCodeController =
      TextEditingController();
  late String _otp;
  bool _isResending = false;

  @override
  void initState() {
    super.initState();
    _otp = widget.otp;
  }

  @override
  void dispose() {
    verificationCodeController.dispose();
    super.dispose();
  }

  Future<void> _resendVerificationEmail() async {
    if (_isResending) return;

    setState(() => _isResending = true);
    final otp = EmailService.generateOTP();

    try {
      await EmailService.sendEmail(
        toEmail: widget.data['email'].toString(),
        otp: otp,
      );
      if (!mounted) return;

      setState(() {
        _otp = otp;
        _isResending = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Verification email sent again.')),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() => _isResending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not resend verification email: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "Check Your Email",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16.0),
          const Text(
            "A six digit verification code has been sent to your email. Please enter the code below to verify your email address.",
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16.0),
          TextField(
            controller: verificationCodeController,
            decoration: const InputDecoration(
              labelText: "Verification Code",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16.0),
          ElevatedButton(
            onPressed: () {
              final text = verificationCodeController.text.trim();
              if (text == _otp) {
                // Verification successful, navigate to the next screen
                context.push("/vehicle_info", extra: {"data": widget.data});
              } else {
                // Verification failed, show an error message
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Invalid verification code")),
                );
              }
            },
            child: const Text("Submit"),
          ),
          const SizedBox(height: 8.0),
          ElevatedButton(
            onPressed: _isResending ? null : _resendVerificationEmail,
            child: Text(
              _isResending ? "Sending..." : "Resend Verification Email",
            ),
          ),
        ],
      ),
    );
  }
}
