import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../widgets/charts.dart';
import '../widgets/tripTop_card.dart';

class TripDetailsScreen extends StatelessWidget {
  final Map<dynamic, dynamic> telemetryData;

  const TripDetailsScreen({super.key, required this.telemetryData});

  List<Map<dynamic, dynamic>> get _telemetry {
    final dynamic telemetry = telemetryData['telemetry'];
    if (telemetry is! List) {
      return [];
    }
    return telemetry.whereType<Map>().toList();
  }

  ({List<FlSpot> spots, List<String> times}) _formatTelemetry(
    String itemToFormat,
  ) {
    final List<FlSpot> items = [];
    final List<String> times = [];

    for (final Map<dynamic, dynamic> item in _telemetry) {
      final num? value = _number(item[itemToFormat]);
      final DateTime? timestamp = DateTime.tryParse(
        item['timestamp']?.toString() ?? '',
      );
      if (value == null || timestamp == null) {
        continue;
      }

      items.add(FlSpot(items.length.toDouble(), value.toDouble()));
      times.add(DateFormat('HH:mm').format(timestamp.toLocal()));
    }

    return (spots: items, times: times);
  }

  num? _number(dynamic value) {
    if (value is num) {
      return value;
    }
    return num.tryParse(value?.toString() ?? '');
  }

  double _distance() {
    double totalDistance = 0;
    final List<Map<dynamic, dynamic>> points = _telemetry;

    for (int i = 1; i < points.length; i++) {
      final DateTime? start = DateTime.tryParse(
        points[i - 1]['timestamp']?.toString() ?? '',
      );
      final DateTime? end = DateTime.tryParse(
        points[i]['timestamp']?.toString() ?? '',
      );
      final num? startSpeed = _number(points[i - 1]['speed']);
      final num? endSpeed = _number(points[i]['speed']);

      if (start == null ||
          end == null ||
          startSpeed == null ||
          endSpeed == null) {
        continue;
      }

      final double timeDiff = end.difference(start).inSeconds.toDouble();
      if (timeDiff <= 0) {
        continue;
      }

      final double speedAverage = (startSpeed + endSpeed) / 2;
      totalDistance += speedAverage * (timeDiff / 3600);
    }

    return (totalDistance * 100).round() / 100;
  }

  int _averageSpeed() {
    final List<Map<dynamic, dynamic>> points = _telemetry;
    if (points.length < 2) {
      return 0;
    }

    final DateTime? start = DateTime.tryParse(
      points.first['timestamp']?.toString() ?? '',
    );
    final DateTime? end = DateTime.tryParse(
      points.last['timestamp']?.toString() ?? '',
    );
    if (start == null || end == null) {
      return 0;
    }

    final double totalHours = end.difference(start).inSeconds / 3600;
    if (totalHours <= 0) {
      return 0;
    }

    return (_distance() / totalHours).round();
  }

  String _duration() {
    final List<Map<dynamic, dynamic>> points = _telemetry;
    if (points.length < 2) {
      return 'Unavailable';
    }

    final DateTime? start = DateTime.tryParse(
      points.first['timestamp']?.toString() ?? '',
    );
    final DateTime? end = DateTime.tryParse(
      points.last['timestamp']?.toString() ?? '',
    );
    if (start == null || end == null || end.isBefore(start)) {
      return 'Unavailable';
    }

    final Duration tripDuration = end.difference(start);
    if (tripDuration.inHours > 0) {
      return '${tripDuration.inHours}h ${tripDuration.inMinutes.remainder(60)}m';
    }
    if (tripDuration.inMinutes > 0) {
      return '${tripDuration.inMinutes}m ${tripDuration.inSeconds.remainder(60)}s';
    }
    return '${tripDuration.inSeconds}s';
  }

  Widget _buildChartSection({
    required String title,
    required String subtitle,
    required String metric,
    required String unit,
  }) {
    final ({List<FlSpot> spots, List<String> times}) formatted =
        _formatTelemetry(metric);

    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      decoration: BoxDecoration(
        color: const Color(0xFF0A2034),
        borderRadius: BorderRadius.circular(20.0),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16.0, 17.0, 16.0, 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16.0,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4.0),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 12.0, color: Colors.white60),
            ),
            const SizedBox(height: 10.0),
            Charts(
              data: formatted.spots,
              timeLabels: formatted.times,
              yAxisUnit: unit,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final DateTime? startTime = DateTime.tryParse(
      telemetryData['start_time']?.toString() ?? '',
    );
    final String tripDate = startTime == null
        ? 'Trip details'
        : DateFormat('EEEE, MMM d').format(startTime.toLocal());

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Trip Details'),
      ),
      body: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20.0, 18.0, 20.0, 28.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  tripDate,
                  style: const TextStyle(
                    fontSize: 22.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6.0),
                const Text(
                  'A summary of your drive and vehicle telemetry.',
                  style: TextStyle(fontSize: 14.0, color: Colors.white70),
                ),
                const SizedBox(height: 18.0),
                TripTopCard(
                  miles: _distance(),
                  averageSpeed: _averageSpeed(),
                  duration: _duration(),
                ),
                const SizedBox(height: 8.0),
                _buildChartSection(
                  title: 'Speed',
                  subtitle: 'Vehicle speed throughout the trip',
                  metric: 'speed',
                  unit: 'mph',
                ),
                _buildChartSection(
                  title: 'Engine RPM',
                  subtitle: 'Engine revolutions per minute',
                  metric: 'rpm',
                  unit: 'RPM',
                ),
                _buildChartSection(
                  title: 'Coolant temperature',
                  subtitle: 'Engine coolant temperature during the trip',
                  metric: 'coolant_temperature',
                  unit: '°C',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
