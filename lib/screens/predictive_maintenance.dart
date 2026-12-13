import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../Util/api_service.dart';
import '../Util/user_data.dart';
import '../widgets/predictive_card.dart';

class PredictiveMaintenanceScreen extends StatefulWidget {
  const PredictiveMaintenanceScreen({super.key});

  @override
  State<PredictiveMaintenanceScreen> createState() =>
      _PredictiveMaintenanceScreenState();
}

class _PredictiveMaintenanceScreenState
    extends State<PredictiveMaintenanceScreen> {
  List<PredictiveSystem> _systems = [];
  bool _isLoading = true;
  bool _hasTelemetry = false;
  String? _error;

  String? get _vehicleId {
    final id = context.read<UserData>().vehicleInfo?['id']?.toString();
    return id == null || id.isEmpty ? null : id;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadTelemetry());
  }

  Future<void> _loadTelemetry({bool showLoading = true}) async {
    final vehicleId = _vehicleId;
    if (vehicleId == null) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'Add a vehicle to start collecting telemetry.';
        _hasTelemetry = false;
        _systems = [];
      });
      return;
    }

    setState(() {
      if (showLoading) _isLoading = true;
      _error = null;
      if (showLoading) {
        _hasTelemetry = false;
        _systems = [];
      }
    });

    final response = await ApiService.fetchData(
      dest: 'telemetry?vehicle_id=${Uri.encodeQueryComponent(vehicleId)}',
    );
    if (!mounted) return;

    if (response == null) {
      setState(() {
        _isLoading = false;
        _error =
            'Could not check vehicle data. Check your connection and retry.';
      });
      return;
    }

    final telemetry = response['telemetry'];
    if (response['success'] == true && telemetry is List) {
      if (telemetry.isNotEmpty) {
        await _loadSystemHealthAssessments(vehicleId);
      } else {
        setState(() {
          _isLoading = false;
          _hasTelemetry = false;
          _systems = [];
        });
      }
      return;
    }

    if (response['success'] == false &&
        response['message'] == 'No telemetry data found') {
      setState(() {
        _isLoading = false;
        _hasTelemetry = false;
        _systems = [];
      });
      return;
    }

    setState(() {
      _isLoading = false;
      _error = 'Could not check vehicle data. Please retry.';
    });
  }

  Future<void> _refreshTelemetry() => _loadTelemetry(showLoading: false);

  Future<void> _loadSystemHealthAssessments(String vehicleId) async {
    final response = await ApiService.fetchData(
      dest:
          'system_health_assessments?vehicle_id=${Uri.encodeQueryComponent(vehicleId)}',
    );
    if (!mounted) return;

    final assessments = response?['assessments'];
    if (response?['success'] != true || assessments is! List) {
      setState(() {
        _isLoading = false;
        _error = 'Could not load vehicle health assessments. Please retry.';
      });
      return;
    }

    final systems = assessments
        .whereType<Map>()
        .map(
          (assessment) =>
              PredictiveSystem.fromJson(Map<String, dynamic>.from(assessment)),
        )
        .toList();
    setState(() {
      _isLoading = false;
      _hasTelemetry = true;
      _systems = systems;
    });
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refreshTelemetry,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20.0, 22.0, 20.0, 28.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Predictive maintenance',
                  style: TextStyle(fontSize: 24.0, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6.0),
                const Text(
                  'Vehicle health information based on your vehicle data.',
                  style: TextStyle(
                    fontSize: 14.0,
                    height: 1.4,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 20.0),
                _isLoading ||
                        _error != null ||
                        !_hasTelemetry ||
                        _systems.isEmpty
                    ? _buildStatus()
                    : _buildSystemCards(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatus() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final error = _error;
    if (error != null) {
      return _statusCard(
        icon: Icons.error_outline_rounded,
        title: error,
        action: error.startsWith('Could not')
            ? TextButton(onPressed: _loadTelemetry, child: const Text('Retry'))
            : null,
      );
    }

    if (!_hasTelemetry) {
      return _statusCard(
        icon: Icons.sensors_rounded,
        title:
            'Keep driving with DriveSense connected. We’re collecting your vehicle data.',
      );
    }

    return _statusCard(
      icon: Icons.info_outline_rounded,
      title:
          'Telemetry is available, but no system health assessments have been saved yet.',
    );
  }

  Widget _buildSystemCards() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'System overview',
                style: TextStyle(fontSize: 17.0, fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              '${_systems.length} systems',
              style: const TextStyle(fontSize: 12.0, color: Colors.white60),
            ),
          ],
        ),
        const SizedBox(height: 13.0),
        LayoutBuilder(
          builder: (context, constraints) {
            final useTwoColumns = constraints.maxWidth >= 620.0;
            final cardWidth = useTwoColumns
                ? (constraints.maxWidth - 14.0) / 2
                : constraints.maxWidth;

            return Wrap(
              spacing: 14.0,
              runSpacing: 14.0,
              children: _systems
                  .map(
                    (system) => SizedBox(
                      width: cardWidth,
                      child: PredictiveCard(
                        system: system,
                        onTap: () => context.push(
                          '/predictive_maintenance/details',
                          extra: system,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _statusCard({
    required IconData icon,
    required String title,
    Widget? action,
  }) {
    return Container(
      padding: const EdgeInsets.all(18.0),
      decoration: BoxDecoration(
        color: const Color(0xFF0A2034),
        borderRadius: BorderRadius.circular(20.0),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.lightBlueAccent, size: 25.0),
          const SizedBox(width: 14.0),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 14.0,
                height: 1.4,
                color: Colors.white70,
              ),
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}
