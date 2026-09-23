import "package:flutter/material.dart";


class DiagnosticScreen extends StatelessWidget {

  final Map<String, dynamic> data;

  const DiagnosticScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    print("Diagnostic Data");
    print(data);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: const Text("Diagnostic Screen"),
      ),
      body: SingleChildScrollView(
        child: 
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
            SizedBox(height: 16),
            Text(
              data['title'] ?? 'Unknown Issue',
              style: TextStyle(fontSize: Theme.of(context).textTheme.bodyLarge?.fontSize, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Divider(),
            Text(
              "Description",
              style: TextStyle(fontSize: Theme.of(context).textTheme.bodyMedium?.fontSize, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 5),
            Text(
              data['description'] ?? 'No description available',
              style: TextStyle(fontSize: Theme.of(context).textTheme.bodySmall?.fontSize),
            ),
            SizedBox(height: 16),
            Text(
              "Severity",
              style: TextStyle(fontSize: Theme.of(context).textTheme.bodyMedium?.fontSize, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 5),
            Text(
              data['severity'] ?? 'Unknown',
              style: TextStyle(fontSize: Theme.of(context).textTheme.bodySmall?.fontSize),
            ),
            SizedBox(height: 16),
            Text(
              "Is it safe to drive?",
              style: TextStyle(fontSize: Theme.of(context).textTheme.bodyMedium?.fontSize, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 5),
            Text(
              "No",
              style: TextStyle(fontSize: Theme.of(context).textTheme.bodySmall?.fontSize),
            ),
            SizedBox(height: 16),
            Text(
              "Possible Causes",
              style: TextStyle(fontSize: Theme.of(context).textTheme.bodyMedium?.fontSize, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 5),
            data['causes'] != null && data['causes'] is List
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: (data['causes'] as List).map((cause) {
                      return Text(
                        "- $cause",
                        style: TextStyle(fontSize: Theme.of(context).textTheme.bodySmall?.fontSize),
                      );
                    }).toList(),
                  )
                : Text(
                    "No possible causes available",
                    style: TextStyle(fontSize: Theme.of(context).textTheme.bodySmall?.fontSize),
                  ),
            SizedBox(height: 16),
            Text(
              "Recommended Action",
              style: TextStyle(fontSize: Theme.of(context).textTheme.bodyMedium?.fontSize, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 5),
            Text(
              data['recommended'] ?? 'No recommended action available',
              style: TextStyle(fontSize: Theme.of(context).textTheme.bodySmall?.fontSize),
            ),
            SizedBox(height: 16),
            Text(
              "Approximate Repair Cost",
              style: TextStyle(fontSize: Theme.of(context).textTheme.bodyMedium?.fontSize, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 5),
            Text(
              data['cost_to_repair'] ?? 'Cost not available',
              style: TextStyle(fontSize: Theme.of(context).textTheme.bodySmall?.fontSize),
            ),
          ],
        ),
      ),  
      ),
      bottomNavigationBar: BottomAppBar(
        child: TextButton(
          onPressed: () {
            // Add your button action here
          },
          child: const Text("Ask Drivesense AI"),
        ),
      ),
    );
  }
}