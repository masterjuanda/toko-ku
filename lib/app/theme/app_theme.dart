import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFF1F4E79);
  static const Color accentColor = Color(0xFFC55A11);
  static const Color bgColor = Color(0xFFFAFAFA);
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    primaryColor: primaryColor, 
    scaffoldBackgroundColor: bgColor,
    appBarTheme: const AppBarTheme(
      backgroundColor: primaryColor,
      elevation: 0,
      iconTheme: IconThemeData(color: Colors.white),
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}
