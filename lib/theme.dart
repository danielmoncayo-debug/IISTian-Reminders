import 'package:flutter/material.dart';

class AppTheme {
  // Category colors
  static Map<String, Color> categoryColors = {
    'Work': Colors.blue,
    'Personal': Colors.green,
    'Other': Colors.orange,
    'General': Colors.grey,
  };

  // Urgency labels
  static Map<int, String> urgencyLabels = {
    1: 'Low',
    2: 'Medium',
    3: 'High',
    4: 'Critical',
  };

  // Brighter urgency colors
  static Map<int, Color> urgencyColors = {
    1: Colors.lightGreenAccent.shade700,
    2: Colors.yellowAccent.shade700,
    3: Colors.deepOrangeAccent.shade400,
    4: Colors.redAccent.shade400,
  };

  // Light theme
  static final light = ThemeData(
    brightness: Brightness.light,
    primarySwatch: Colors.blue,
    scaffoldBackgroundColor: Colors.grey.shade100, // soft background
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.blue.shade300,
      foregroundColor: Colors.white,
    ),
    cardColor: Colors.white.withOpacity(0.9), // soft white card
    floatingActionButtonTheme:
        FloatingActionButtonThemeData(backgroundColor: Colors.blue.shade400),
  );

  // Dark theme
  static final dark = ThemeData(
    brightness: Brightness.dark,
    primarySwatch: Colors.blue,
    scaffoldBackgroundColor: Colors.grey.shade900,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.blue.shade700,
      foregroundColor: Colors.white,
    ),
    cardColor: Colors.grey.shade800, // valid dark shade
    floatingActionButtonTheme:
        FloatingActionButtonThemeData(backgroundColor: Colors.blue.shade600),
  );
}