import 'package:flutter/material.dart';
import 'package:mobile/Util/api_service.dart';
import 'package:provider/provider.dart';
import '../widgets/high_priority_card.dart';
import '../widgets/medium_priority_card.dart';
import '../widgets/low_priority_card.dart';
import '../Util/user_data.dart';

class DiagnosticsScreen extends StatelessWidget {
  const DiagnosticsScreen({super.key});
  

  @override
  Widget build(BuildContext context) {
    final diagnostics = context.watch<UserData>().diagnosticInfo;
    print("Diagnostics Info");
    print(diagnostics);
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Text(
              diagnostics!=null && diagnostics.isNotEmpty?"${diagnostics.length} Issues Detected":'No Issues Detected',
              style: TextStyle(
                fontSize: Theme.of(context).textTheme.bodyLarge?.fontSize,
                fontWeight: FontWeight.bold,
              ),
            ),
           SizedBox(height: 18),
            if (diagnostics != null && diagnostics.isNotEmpty)
              ...diagnostics.map((diagnostic) {
                final priority = diagnostic['severity'] ?? 'low';
                switch (priority) {
                  case 'high':
                    return HighPriorityCard(diagnostic: diagnostic);
                  case 'medium':
                    return MediumPriorityCard(diagnostic: diagnostic);
                  default:
                    return LowPriorityCard(diagnostic: diagnostic);
                }
              }).toList(),
          ],
        ),     ),
    );
  }
}