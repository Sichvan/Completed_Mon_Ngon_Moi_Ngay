import 'package:flutter/material.dart';

// --- Theme Sáng ---
final ThemeData lightTheme = ThemeData(
  brightness: Brightness.light,
  primarySwatch: Colors.orange, // Giữ nguyên màu cam
  primaryColor: Colors.orange, // Định nghĩa màu chính
  useMaterial3: true,
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.orange, // AppBar màu cam
    foregroundColor: Colors.white, // Chữ trên AppBar màu trắng
  ),
  scaffoldBackgroundColor: Colors.grey[100], // Màu nền chung
);


/// Theme tối
final ThemeData darkTheme = ThemeData(
  brightness: Brightness.dark,
  primarySwatch: Colors.blue,
  useMaterial3: true,
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.black,
    foregroundColor: Colors.white,
  ),
);