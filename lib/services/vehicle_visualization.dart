import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/vehicle_visualization.dart';

class VehicleVisualizationService {
  final String baseUrl;

  VehicleVisualizationService({
    required this.baseUrl,
  });

  Future<VehicleVisualization> getVehicleVisualization({
    required String make,
    required String model,
    required int year,
  }) async {
    final uri = Uri.parse(
      '$baseUrl/api/vehicle-visualization/'
      '${Uri.encodeComponent(make)}/'
      '${Uri.encodeComponent(model)}/'
      '$year',
    );

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load vehicle visualization: '
        '${response.statusCode}',
      );
    }

    final data = jsonDecode(response.body);
    print(data);

    return VehicleVisualization.fromJson(data);
  }
}