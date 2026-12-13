import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:mobile/Util/firebase_api.dart';
import 'package:provider/provider.dart';
import "Util/user_data.dart";
import 'themes/dark_theme.dart';
import 'services/router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await FirebaseApi().initNotifications();

  runApp(
    ChangeNotifierProvider(
      create: (_) => UserData.instance,
      child: const MyApp(),
    ),
  );
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: "DriveSense AI",
      theme: darkTheme,
      routerConfig: router,
    );
  }
  // @override
  // Widget build(BuildContext context) {
  //   return MaterialApp(
  //     debugShowCheckedModeBanner: false,
  //     title: 'DriveSense AI',
  //     theme: darkTheme,
  //     home: const HomeScreen(),
  //   );
  // }
}

// class SplashHomePage extends StatelessWidget {
//   const SplashHomePage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFF050B14),
//       body: SafeArea(
//         child: Center(
//           child: ConstrainedBox(
//             constraints: const BoxConstraints(maxWidth: 420),
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
//               child: Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.only(top: 26, left: 18, right: 18, bottom: 20),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF080F1C),
//                   borderRadius: BorderRadius.circular(28),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.18),
//                       blurRadius: 24,
//                       offset: const Offset(0, 12),
//                     ),
//                   ],
//                 ),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     const SizedBox(height: 14),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Container(
//                           width: 26,
//                           height: 26,
//                           decoration: BoxDecoration(
//                             gradient: const LinearGradient(
//                               colors: [Color(0xFF38BDF8), Color(0xFF1D4ED8)],
//                               begin: Alignment.topLeft,
//                               end: Alignment.bottomRight,
//                             ),
//                             borderRadius: BorderRadius.circular(13),
//                           ),
//                           child: const Icon(
//                             Icons.directions_car_rounded,
//                             color: Colors.white,
//                             size: 16,
//                           ),
//                         ),
//                         const SizedBox(width: 10),
//                         const Text(
//                           'DriveSense AI',
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontSize: 28,
//                             fontWeight: FontWeight.w700,
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 22),
//                     const Text(
//                       'Understand your car.',
//                       textAlign: TextAlign.center,
//                       style: TextStyle(
//                         color: Color(0xFFE8EEF7),
//                         fontSize: 22,
//                         fontWeight: FontWeight.w600,
//                         height: 1.2,
//                       ),
//                     ),
//                     const Text(
//                       'Before it becomes a problem.',
//                       textAlign: TextAlign.center,
//                       style: TextStyle(
//                         color: Color(0xFFE8EEF7),
//                         fontSize: 22,
//                         fontWeight: FontWeight.w600,
//                         height: 1.2,
//                       ),
//                     ),
//                     const SizedBox(height: 18),
//                     Container(
//                       width: 220,
//                       height: 150,
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(20),
//                         gradient: const LinearGradient(
//                           colors: [Color(0xFF0E172B), Color(0xFF0B1220)],
//                           begin: Alignment.topCenter,
//                           end: Alignment.bottomCenter,
//                         ),
//                         border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.2),
//                       ),
//                       child: Padding(
//                         padding: const EdgeInsets.all(16),
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Expanded(
//                               child: Column(
//                                 mainAxisAlignment: MainAxisAlignment.center,
//                                 children: [
//                                   Container(
//                                     width: 66,
//                                     height: 66,
//                                     decoration: BoxDecoration(
//                                       color: const Color(0xFF101B2F),
//                                       borderRadius: BorderRadius.circular(16),
//                                       border: Border.all(color: const Color(0xFF2B6EEA), width: 1.3),
//                                     ),
//                                     child: const Icon(
//                                       Icons.memory_rounded,
//                                       color: Colors.white,
//                                       size: 28,
//                                     ),
//                                   ),
//                                   const SizedBox(height: 8),
//                                   const Text(
//                                     'AI diagnostics',
//                                     style: TextStyle(
//                                       color: Colors.white70,
//                                       fontSize: 12,
//                                       fontWeight: FontWeight.w500,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             const SizedBox(width: 12),
//                             Expanded(
//                               child: Container(
//                                 height: 110,
//                                 padding: const EdgeInsets.all(10),
//                                 decoration: BoxDecoration(
//                                   color: const Color(0xFF0A1322),
//                                   borderRadius: BorderRadius.circular(12),
//                                   border: Border.all(color: Colors.white.withOpacity(0.08)),
//                                 ),
//                                 child: Column(
//                                   mainAxisAlignment: MainAxisAlignment.center,
//                                   children: const [
//                                     Icon(Icons.signal_cellular_alt_rounded, color: Color(0xFF38BDF8), size: 30),
//                                     SizedBox(height: 8),
//                                     Text(
//                                       'Vehicle health',
//                                       textAlign: TextAlign.center,
//                                       style: TextStyle(
//                                         color: Colors.white,
//                                         fontSize: 11,
//                                         fontWeight: FontWeight.w600,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 24),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: List.generate(
//                         4,
//                         (index) => Container(
//                           margin: const EdgeInsets.symmetric(horizontal: 4),
//                           width: index == 0 ? 10 : 8,
//                           height: 8,
//                           decoration: BoxDecoration(
//                             color: index == 0 ? const Color(0xFF64B5F6) : Colors.white.withOpacity(0.4),
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 26),
//                     SizedBox(
//                       width: double.infinity,
//                       child: ElevatedButton(
//                         onPressed: () {},
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: const Color(0xFF2F6BFF),
//                           foregroundColor: Colors.white,
//                           padding: const EdgeInsets.symmetric(vertical: 16),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                         ),
//                         child: const Text(
//                           'Get Started',
//                           style: TextStyle(
//                             fontSize: 18,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 12),
//                     SizedBox(
//                       width: double.infinity,
//                       child: OutlinedButton(
//                         onPressed: () {},
//                         style: OutlinedButton.styleFrom(
//                           foregroundColor: Colors.white,
//                           side: BorderSide(color: Colors.white.withOpacity(0.3), width: 1.2),
//                           padding: const EdgeInsets.symmetric(vertical: 16),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                         ),
//                         child: const Text(
//                           'Sign In',
//                           style: TextStyle(
//                             fontSize: 18,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
