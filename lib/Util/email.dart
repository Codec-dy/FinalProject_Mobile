import "package:flutter/material.dart";
import "dart:convert";
import "dart:math";
import "package:http/http.dart" as http;

class EmailService {
  static const String _serviceId = "service_i1goz5n";
  static const String _templateId = "template_ovtr4c6";
  static const String _publickey = "OQEwQrLJcIzvbzV3O";
  static const String _accessToken = "fgqCbDD4vCL-X3B618w5G";


  static String generateOTP() {
    final random = Random();
    final code = random.nextInt(900000) + 100000; // Generates 100000–999999
    return code.toString();
  }

  static Future<void> sendEmail({
    required String toEmail,
    required String otp,
  }) async {
    final url = Uri.parse("https://api.emailjs.com/api/v1.0/email/send");
    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "service_id": _serviceId,
        "template_id": _templateId,
        "user_id": _publickey,
        "accessToken": _accessToken,
        "template_params": {
          "email": toEmail,
          "passcode": otp,
          
        },
      }),
    );
// Add these debug statements before checking status code:
  debugPrint('EmailJS Status Code: ${response.statusCode}');
  debugPrint('EmailJS Response Body: ${response.body}');

    if (response.statusCode != 200) {
      throw Exception("Failed to send email");
    }
  }
}

