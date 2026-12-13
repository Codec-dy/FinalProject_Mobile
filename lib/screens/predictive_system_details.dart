import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/predictive_card.dart';

class PredictiveSystemDetailsScreen extends StatelessWidget {
  final PredictiveSystem system;

  const PredictiveSystemDetailsScreen({required this.system, super.key});

  Color _statusColor() {
    switch (system.status) {
      case 'good':
        return const Color(0xFF65D6A3);
      case 'monitor':
      case 'investigation_recommended':
        return const Color(0xFFFFC66D);
      case 'urgent_attention':
        return const Color(0xFFFF7373);
      default:
        return Colors.lightBlueAccent;
    }
  }

  Widget _buildSection({
    required String title,
    required String content,
    required IconData icon,
    Color iconColor = Colors.lightBlueAccent,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17.0),
      decoration: BoxDecoration(
        color: const Color(0xFF0A2034),
        borderRadius: BorderRadius.circular(18.0),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 20.0),
          const SizedBox(width: 12.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 7.0),
                Text(
                  content,
                  style: const TextStyle(
                    fontSize: 13.0,
                    height: 1.45,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color statusColor = _statusColor();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20.0, 18.0, 20.0, 28.0),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.arrow_back_rounded, size: 18.0),
                  label: const Text('Vehicle health'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white70,
                    padding: EdgeInsets.zero,
                  ),
                ),
              ),
              const SizedBox(height: 12.0),
              Row(
                children: [
                  Container(
                    width: 50.0,
                    height: 50.0,
                    decoration: BoxDecoration(
                      color: Colors.lightBlueAccent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(15.0),
                    ),
                    child: Icon(
                      system.icon,
                      color: Colors.lightBlueAccent,
                      size: 26.0,
                    ),
                  ),
                  const SizedBox(width: 14.0),
                  Expanded(
                    child: Text(
                      system.title,
                      style: const TextStyle(
                        fontSize: 22.0,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20.0),
              Container(
                padding: const EdgeInsets.all(17.0),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(18.0),
                  border: Border.all(
                    color: statusColor.withValues(alpha: 0.25),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.circle, size: 10.0, color: statusColor),
                        const SizedBox(width: 8.0),
                        Text(
                          system.statusLabel,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 14.0,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 9.0),
                    Text(
                      system.summary,
                      style: const TextStyle(
                        fontSize: 13.0,
                        height: 1.45,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              if (system.supportingEvidence.isNotEmpty) ...[
                const SizedBox(height: 14.0),
                _buildSection(
                  title: 'Supporting evidence',
                  content: system.supportingEvidence.join('\n'),
                  icon: Icons.analytics_outlined,
                ),
              ],
              if (system.limitations.isNotEmpty) ...[
                const SizedBox(height: 14.0),
                _buildSection(
                  title: 'Limitations',
                  content: system.limitations.join('\n'),
                  icon: Icons.info_outline_rounded,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
