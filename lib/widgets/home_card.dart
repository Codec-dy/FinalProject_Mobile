import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomeCard extends StatelessWidget {
  const HomeCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
            alignment: Alignment.topCenter,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
               mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
              Icon(
                      Icons.directions_car_rounded,
                      color: Colors.white,
                      size: 24,
              ),
              Text(
                "Drive",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: Theme.of(context).textTheme.bodyLarge?.fontSize),
              ), 
              Text(
                "Sense AI",
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold),

              ),
            ],),
         
          SizedBox(height: 26.0),
          Text(
             "Understand your car.",

           ),
          Text(
            "Before it Becomes a problem",
            
          ),
          SizedBox(height: 100.0),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
            onPressed: () {
              // Add your button action here
              context.push('/signup');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
            ),
            child: const Text("Get Started"),

          )
          ),
         SizedBox(
            width: double.infinity,
            child: ElevatedButton(
            onPressed: () {
              // Add your button action here
              context.push('/login');
            },
            style: ElevatedButton.styleFrom(
              side: const BorderSide(color: Colors.grey, width: 1),
              backgroundColor: Colors.transparent,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
            ),
            child: Text("Sign in"),

          ),
        ),
          ],
        )
    ); 
  }
}