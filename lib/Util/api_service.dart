import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ApiService {
  // Use http://10.0.2.2:8000 for local servers on Android Emulator
  // Use http://localhost:8000 for iOS Simulator or Web
 
  static const String baseUrl = 'http://10.28.49.75:8000/api';

  static Future<Map<String, dynamic>?> sendData({
    required String dest,
    required Map<String, dynamic> bodyJson,
  }) async {
    final url = Uri.parse('$baseUrl/$dest');

    try {
      print("Sending data to $url with body: $bodyJson");
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer YOUR_AUTH_TOKEN', // If needed
        },
        body: jsonEncode({
          ...bodyJson,
        }),
      );

      // Check for success (HTTP status 200 OK or 201 Created)
      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        return responseData;
      } else {
        debugPrint('Server Error (${response.statusCode}): ${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint('Network error occurred: $e');
      return null;
    }
  }
  static Future<Map<String, dynamic>?> fetchData({
    required String dest,
  }) async {
    final url = Uri.parse('$baseUrl/$dest');

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer YOUR_AUTH_TOKEN', // If needed
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        return responseData;
      } else {
        debugPrint('Server Error (${response.statusCode}): ${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint('Network error occurred: $e');
      return null;
    }
  }
}