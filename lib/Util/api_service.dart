import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ApiService {
  // Use http://10.0.2.2:8000 for local servers on Android Emulator
  // Use http://localhost:8000 for iOS Simulator or Web
 
  static const String baseUrl = 'https://finalproject-backend-3r92.onrender.com/api';
  // static const String baseUrl = 'http://10.28.49.75:8000/api';

  static Future<Map<String, dynamic>?> sendData({
    required String dest,
    required Map<String, dynamic> bodyJson,
  }) async {
    final url = Uri.parse('$baseUrl/$dest');

    try {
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

  static Future<Map<String, dynamic>?> updateData({
    required String dest,
    required Map<String, dynamic> bodyJson,
  }) async {
    final url = Uri.parse('$baseUrl/$dest');

    try {
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': '******',
        },
        body: jsonEncode(bodyJson),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        debugPrint('Server Error (${response.statusCode}): ${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint('Network error occurred: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> deleteData({
    required String dest,
  }) async {
    final url = Uri.parse('$baseUrl/$dest');

    try {
      final response = await http.delete(
        url,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': '******',
        },
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        if (response.body.isEmpty) {
          return {'success': true};
        }
        return jsonDecode(response.body) as Map<String, dynamic>;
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