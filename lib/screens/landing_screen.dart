import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../Util/user_data.dart';
import './vehicle_viewer.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data =  context.watch<UserData>();
    final user = data.userData;
    final vehicle = data.vehicleInfo;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Text(vehicle!=null?'${vehicle["year"]} ${vehicle["make"]} ${vehicle["model"]}':'...'),
                          Text(vehicle!=null?'${vehicle["mileage"]} mileage':"..."),
                          Text('Vehicle connected', style: TextStyle(color: Colors.green, fontSize: 13),)
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            Text('Vehicle Health'),
                            SizedBox(height: 16),
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox(
                                  width: 300,
                                  height: 300,
                                  child: CircularProgressIndicator(
                                    value: 0.8,
                                    strokeWidth: 14,
                                    strokeCap: StrokeCap.round, // Smooth rounded edges

                                    
                                    ),
                                ),
                                SizedBox(
                                    width: 290,
                                    height: 290,
                                    child: CircularProgressIndicator(
                                      value: 0.8,
                                      strokeWidth: 14,
                                      strokeCap: StrokeCap.round, // Smooth rounded edges
                                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.blueAccent),
                                    ),
                                  ),
                                 SizedBox(
                                  width: 200,
                                  height: 200,
                                  child: Vehicle3DTestScreen()
                                ),  
                              ],
                            ),
                            SizedBox(height: 16),
                            Text('Good condition'),
                            SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                Column(
                                  children: [
                                    Icon(Icons.engineering),
                                    SizedBox(height: 8),
                                    Text('Engine'),
                                  ],
                                ),
                                SizedBox(width: 16),
                                Column(
                                  children: [
                                    Icon(Icons.battery_charging_full),
                                    SizedBox(height: 8),
                                    Text('Battery'),
                                  ],
                                ),
                                SizedBox(width: 16),
                                Column(
                                  children: [
                                    Icon(Icons.mode_fan_off_rounded),
                                    SizedBox(height: 8),
                                    Text('Cooling'),
                                  ],
                                ),
                              ],
                            )
                          ],
                        ),
                      ),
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
}