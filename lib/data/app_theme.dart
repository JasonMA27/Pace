import 'package:flutter/material.dart';

// shared app theme class that changes the apps primary color across all screens
class AppTheme {
  static final ValueNotifier<Color> selectedColor =
      ValueNotifier<Color>(const Color(0xFF8A9A86));

  static String selectedTheme = '';
}