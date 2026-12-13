import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../Util/user_data.dart';

class DiagnosticsScreen extends StatelessWidget {
  const DiagnosticsScreen({super.key});

  Color _severityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'high':
        return const Color(0xFFFF7373);
      case 'medium':
        return const Color(0xFFFFC66D);
      default:
        return const Color(0xFF65D6A3);
    }
  }

  String _formatDate(dynamic value) {
    if (value == null) {
      return 'Date unavailable';
    }

    final DateTime? date = DateTime.tryParse(value.toString());
    if (date == null) {
      return 'Date unavailable';
    }

    final DateTime localDate = date.toLocal();
    return '${localDate.year}-${localDate.month.toString().padLeft(2, '0')}-${localDate.day.toString().padLeft(2, '0')}';
  }

  Widget _buildSeverityCount({
    required String label,
    required int count,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14.0),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(
                color: color,
                fontSize: 19.0,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 3.0),
            Text(
              label,
              style: const TextStyle(fontSize: 11.0, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiagnosticCard(
    BuildContext context,
    Map<String, dynamic> diagnostic,
  ) {
    final String rawSeverity = (diagnostic['severity'] ?? 'low').toString();
    final String severity = rawSeverity.isEmpty ? 'low' : rawSeverity;
    final Color severityColor = _severityColor(severity);
    final String title = diagnostic['title']?.toString() ?? 'Unknown Issue';
    final String description =
        diagnostic['description']?.toString() ?? 'No description available';

    return Container(
      margin: const EdgeInsets.only(bottom: 14.0),
      decoration: BoxDecoration(
        color: const Color(0xFF0A2034),
        borderRadius: BorderRadius.circular(18.0),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4.0, color: severityColor),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(17.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10.0,
                            vertical: 6.0,
                          ),
                          decoration: BoxDecoration(
                            color: severityColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20.0),
                          ),
                          child: Text(
                            '${severity[0].toUpperCase()}${severity.substring(1).toLowerCase()} priority',
                            style: TextStyle(
                              color: severityColor,
                              fontSize: 11.0,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Icon(Icons.circle, color: severityColor, size: 8.0),
                      ],
                    ),
                    const SizedBox(height: 13.0),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 7.0),
                    Text(
                      description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.0,
                        height: 1.45,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 14.0),
                    Row(
                      children: [
                        const Icon(
                          Icons.schedule_rounded,
                          size: 15.0,
                          color: Colors.white54,
                        ),
                        const SizedBox(width: 6.0),
                        Text(
                          _formatDate(diagnostic['detected_at']),
                          style: const TextStyle(
                            fontSize: 12.0,
                            color: Colors.white54,
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () {
                            context.push('/diagnostic', extra: diagnostic);
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.lightBlueAccent,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10.0,
                              vertical: 6.0,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('Details'),
                              SizedBox(width: 4.0),
                              Icon(Icons.arrow_forward_rounded, size: 16.0),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 38.0),
      decoration: BoxDecoration(
        color: const Color(0xFF0A2034),
        borderRadius: BorderRadius.circular(20.0),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.check_circle_outline_rounded,
            color: Colors.greenAccent,
            size: 42.0,
          ),
          SizedBox(height: 14.0),
          Text(
            'All clear',
            style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 6.0),
          Text(
            'No diagnostic issues were found for your vehicle.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.0,
              height: 1.4,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>>? diagnostics = context
        .watch<UserData>()
        .diagnosticInfo;
    final List<Map<String, dynamic>> issues = diagnostics ?? [];
    final int highCount = issues
        .where(
          (diagnostic) =>
              (diagnostic['severity'] ?? '').toString().toLowerCase() == 'high',
        )
        .length;
    final int mediumCount = issues
        .where(
          (diagnostic) =>
              (diagnostic['severity'] ?? '').toString().toLowerCase() ==
              'medium',
        )
        .length;
    final int lowCount = issues.length - highCount - mediumCount;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20.0, 22.0, 20.0, 28.0),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Diagnostics',
                style: TextStyle(fontSize: 24.0, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6.0),
              const Text(
                'Review vehicle issues and their priority.',
                style: TextStyle(fontSize: 14.0, color: Colors.white70),
              ),
              const SizedBox(height: 20.0),
              Row(
                children: [
                  _buildSeverityCount(
                    label: 'High',
                    count: highCount,
                    color: _severityColor('high'),
                  ),
                  const SizedBox(width: 10.0),
                  _buildSeverityCount(
                    label: 'Medium',
                    count: mediumCount,
                    color: _severityColor('medium'),
                  ),
                  const SizedBox(width: 10.0),
                  _buildSeverityCount(
                    label: 'Low',
                    count: lowCount,
                    color: _severityColor('low'),
                  ),
                ],
              ),
              const SizedBox(height: 22.0),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Detected issues',
                      style: TextStyle(
                        fontSize: 17.0,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    '${issues.length} total',
                    style: const TextStyle(
                      fontSize: 12.0,
                      color: Colors.white60,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12.0),
              if (diagnostics == null || issues.isEmpty)
                _buildEmptyState()
              else
                ...issues.map(
                  (diagnostic) => _buildDiagnosticCard(context, diagnostic),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
