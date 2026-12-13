import 'package:flutter/material.dart';

class PredictiveSystem {
  final String system;
  final String title;
  final String status;
  final String summary;
  final List<String> supportingEvidence;
  final List<String> limitations;
  final IconData icon;

  const PredictiveSystem({
    required this.system,
    required this.title,
    required this.status,
    required this.summary,
    required this.supportingEvidence,
    required this.limitations,
    required this.icon,
  });

  factory PredictiveSystem.fromJson(Map<String, dynamic> json) {
    final system = json['system']?.toString() ?? 'unknown';
    return PredictiveSystem(
      system: system,
      title: _systemTitle(system),
      status: json['status']?.toString() ?? 'insufficient_data',
      summary: json['summary']?.toString() ?? '',
      supportingEvidence: _stringList(json['supporting_evidence']),
      limitations: _stringList(json['limitations']),
      icon: _systemIcon(system),
    );
  }

  static List<String> _stringList(dynamic value) {
    if (value is! List) return const [];
    return value.whereType<String>().toList();
  }

  static String _systemTitle(String system) {
    switch (system) {
      case 'engine':
        return 'Engine Health';
      case 'transmission':
        return 'Transmission Health';
      case 'brake_system':
        return 'Brake System Health';
      case '12v_battery':
        return 'Battery Health';
      case 'coolant_system':
        return 'Coolant System Health';
      default:
        return system
            .split('_')
            .map(
              (word) => word.isEmpty
                  ? word
                  : '${word[0].toUpperCase()}${word.substring(1)}',
            )
            .join(' ');
    }
  }

  static IconData _systemIcon(String system) {
    switch (system) {
      case 'engine':
        return Icons.engineering_rounded;
      case 'transmission':
        return Icons.settings_rounded;
      case 'brake_system':
        return Icons.tire_repair_rounded;
      case '12v_battery':
        return Icons.battery_charging_full_rounded;
      case 'coolant_system':
        return Icons.water_drop_rounded;
      default:
        return Icons.car_repair_rounded;
    }
  }

  String get statusLabel => status
      .split('_')
      .map(
        (word) => word.isEmpty
            ? word
            : '${word[0].toUpperCase()}${word.substring(1)}',
      )
      .join(' ');
}

class PredictiveCard extends StatelessWidget {
  final PredictiveSystem system;
  final VoidCallback onTap;

  const PredictiveCard({required this.system, required this.onTap, super.key});

  Color _statusColor() {
    switch (system.status) {
      case 'good':
        return const Color(0xFF65D6A3);
      case 'monitor':
        return const Color(0xFFFFC66D);
      case 'investigation_recommended':
        return const Color(0xFFFFC66D);
      case 'urgent_attention':
        return const Color(0xFFFF7373);
      default:
        return Colors.lightBlueAccent;
    }
  }

  IconData _statusIcon() {
    switch (system.status) {
      case 'good':
        return Icons.check_circle_outline_rounded;
      case 'monitor':
      case 'investigation_recommended':
        return Icons.error_outline_rounded;
      case 'urgent_attention':
        return Icons.warning_amber_rounded;
      default:
        return Icons.info_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor();

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(19.0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(19.0),
        child: Ink(
          padding: const EdgeInsets.all(17.0),
          decoration: BoxDecoration(
            color: const Color(0xFF0A2034),
            borderRadius: BorderRadius.circular(19.0),
            border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42.0,
                    height: 42.0,
                    decoration: BoxDecoration(
                      color: Colors.lightBlueAccent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(13.0),
                    ),
                    child: Icon(
                      system.icon,
                      color: Colors.lightBlueAccent,
                      size: 22.0,
                    ),
                  ),
                  const SizedBox(width: 12.0),
                  Expanded(
                    child: Text(
                      system.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15.0,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 19.0,
                    color: Colors.white60,
                  ),
                ],
              ),
              const SizedBox(height: 16.0),
              Row(
                children: [
                  Icon(_statusIcon(), size: 16.0, color: statusColor),
                  const SizedBox(width: 7.0),
                  Text(
                    system.statusLabel,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12.0,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              if (system.summary.isNotEmpty) ...[
                const SizedBox(height: 10.0),
                Text(
                  system.summary,
                  style: const TextStyle(
                    fontSize: 13.0,
                    height: 1.4,
                    color: Colors.white70,
                  ),
                ),
              ],
              if (system.supportingEvidence.isNotEmpty) ...[
                const SizedBox(height: 12.0),
                Text(
                  system.supportingEvidence.join('\n'),
                  style: const TextStyle(
                    fontSize: 12.0,
                    height: 1.4,
                    color: Colors.white70,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
