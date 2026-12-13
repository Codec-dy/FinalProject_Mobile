import 'package:flutter/material.dart';

import '../services/vehicle_visualization.dart';
import '../widgets/model_viewer.dart';

class Vehicle3DTestScreen extends StatefulWidget {
  const Vehicle3DTestScreen({super.key});

  @override
  State<Vehicle3DTestScreen> createState() =>
      _Vehicle3DTestScreenState();
}

class _Vehicle3DTestScreenState
    extends State<Vehicle3DTestScreen> {

  late final VehicleVisualizationService service;

  String? modelUrl;
  String? error;
  bool loading = true;

  @override
  void initState() {
    super.initState();

    service = VehicleVisualizationService(
      baseUrl: 'https://finalproject-backend-3r92.onrender.com',
    );

    loadVehicle();
  }

  Future<void> loadVehicle() async {
    try {
      final vehicle = await service.getVehicleVisualization(
        make: 'Ford',
        model: 'C-Max',
        year: 2016,
      );

      if (!mounted) return;

      setState(() {
        modelUrl = vehicle.modelUrl;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (loading) {
      return const CircularProgressIndicator();
    }

    if (error != null) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Text(
          error!,
          textAlign: TextAlign.center,
        ),
      );
    }

    if (modelUrl == null) {
      return const Text(
        'No 3D model available.',
      );
    }

    return Vehicle3DViewer(
      modelUrl: modelUrl!,
    );
  }
}