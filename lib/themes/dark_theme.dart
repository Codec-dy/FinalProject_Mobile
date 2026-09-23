import "package:flutter/material.dart";



final ThemeData darkTheme = ThemeData(
  brightness: Brightness.dark,
  useMaterial3: true,
  scaffoldBackgroundColor: const Color.fromARGB(255, 1, 18, 34),
  fontFamily: "Roboto",
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: Color.fromARGB(255, 0, 0, 0),
    selectedItemColor: Colors.blue,
    unselectedItemColor: Colors.white,
    
  ),  
  textTheme: const TextTheme(
    bodyMedium: TextStyle(
      fontSize: 18,
    ),

    bodyLarge: TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.bold,
    ),  
    bodySmall: TextStyle(
      fontSize: 16,
    ),

    headlineSmall: TextStyle(
      fontSize: 18,
    ),

    headlineMedium: TextStyle(
      fontSize: 20,
    ),
    
    headlineLarge: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.bold,
    ),
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color.fromARGB(255, 0, 0, 0),
    elevation: 4,
    centerTitle: true,
    titleTextStyle: TextStyle(
      color: Colors.white,
      fontSize: 20,
      fontWeight: FontWeight.bold,
    ),
    iconTheme: IconThemeData(
      color: Color.fromARGB(255, 234, 227, 227),
      size: 24,
      opacity: 1.0,
    ),
  ),
  
);


